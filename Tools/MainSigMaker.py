#!/usr/bin/env python3
"""
MainSigMaker.py — Reusable x86-32 SigMaker & Offset Updater for MU Online main.exe

Subcommands:
  generate  Scan ClientDLL sources for main.exe VAs and build a masked signature DB (JSON).
  scan      Resolve every signature in a DB against a target unpacked_main.exe.
  apply     Preview (default) or apply (--write) resolved offsets to ClientDLL sources.
  make-sig  Generate unique IDA-style signature(s) for a single VA on demand.
  opcodes   Compare ProtocolCore S2C, CStreamPacketEngine::Init, and SetHeadSub opcodes
            between two unpacked_main.exe versions.

Dependencies: Python 3 stdlib, pefile, capstone
"""

import argparse
import glob
import json
import os
import re
import struct
import sys
from collections import Counter, defaultdict
from datetime import datetime, timezone

import pefile
from capstone import CS_ARCH_X86, CS_MODE_32, Cs


# ---------------------------------------------------------------------------
# Non-VA exclusions (colors, hashes, bitmasks, crypto polys, tables)
# ---------------------------------------------------------------------------
EXCLUDED_FILE_NAMES = {
    "AntiHack.cpp",  # g_iAttackKeyTable constants
}

EXCLUDED_GLOBAL_VALS = {
    0x00401000,  # .text section start in MainPatch.cpp scan loop
    0x00FFFFFF,
    0x00FF0000,
    0x0000FF00,
    0x000000FF,
    0x00808080,
    0x00C0C0C0,
    0x01000000,
    0x02000000,
    0x04000000,
    0x08000000,
    0x00FFFF00,
    0x00FF8000,
    0x00A0A0A0,
    0x00FFC8FF,
    0x001EFFFF,
    0x01010101,
    0x0A1E3296,
    0x10213465,  # EncDec.cpp CRC poly
    0x0127409F,  # GrassRenderer.cpp hash
    0x0466F45D,  # GrassRenderer.cpp hash
    0x00603E26,  # LuaConsole.cpp color
    0x006464EB,  # LuaConsole.h color
    0x0096C896,  # LuaConsole.h color
    0x00D2D2D2,  # LuaConsole.h color
}

EXCLUDED_FILE_VALS = {
    ("MainPatch.cpp", 0x00401000),
    ("MainPatch.cpp", 0x01D51FFD),  # tracked separately as section_bound
    ("ModelView.cpp", 0x01010101),
    ("CameraNew.cpp", 0x00FFC8FF),
    ("CameraNew.cpp", 0x0A1E3296),
    ("EncDec.cpp", 0x10213465),
    ("GrassRenderer.cpp", 0x00FF0000),
    ("GrassRenderer.cpp", 0x0127409F),
    ("GrassRenderer.cpp", 0x0466F45D),
    ("UIRender.cpp", 0x00FFFFFF),
    ("LuaConsole.cpp", 0x00603E26),
    ("LuaConsole.h", 0x006464EB),
    ("LuaConsole.h", 0x0096C896),
    ("LuaConsole.h", 0x00D2D2D2),
}

# Known special entries
MAINPATCH_TEXT_END_VAL = 0x01D51FFD
MODELLOOKUP_CONST_VA = 0x00A02696

# Progressive context windows (back, total_len) for .text code signatures
# Prefer forward-only windows first so function-start sigs never depend on the previous function's tail!
CODE_WINDOWS = [
    (0, 24),
    (0, 32),
    (0, 48),
    (0, 64),
    (0, 96),
    (0, 128),
    (8, 48),
    (16, 64),
    (24, 80),
    (32, 96),
    (48, 128),
]

XREF_WINDOWS = [
    (12, 36),
    (16, 48),
    (24, 64),
    (32, 80),
]

# Known anchor patterns for `opcodes` subcommand (1.21.17.0 / 1.21.25.0 compatible)
OPCODE_ANCHORS = {
    "cstream_init": "55 8B EC 51 51 89 4D FC 8B 4D FC E8 ?? ?? ?? ?? 6A 00 6A 01 8D 45 08 50 8B 4D FC E8 ?? ?? ?? ??",
    "set_head_sub": "55 8B EC 51 89 4D FC 8B 45 08 25 FF 00 00 00 0F B6 C0 C1 E0 08 8B 4D 08 C1 E9 08 81 E1 FF 00 00 00 0F B6 C9 03 C1 8B 4D FC 66 89 41 02 C9 C2 04 00",
}


# ---------------------------------------------------------------------------
# PE image helper
# ---------------------------------------------------------------------------
class PEImage:
    def __init__(self, path):
        self.path = path
        self.pe = pefile.PE(path, fast_load=True)
        self.base = self.pe.OPTIONAL_HEADER.ImageBase
        self.size = self.pe.OPTIONAL_HEADER.SizeOfImage
        self.end = self.base + self.size
        self.sections = []
        self.text_sec = None
        for idx, s in enumerate(self.pe.sections):
            name = s.Name.rstrip(b"\x00").decode("latin1").strip()
            if not name:
                name = f"sec{idx}"
            va_start = self.base + s.VirtualAddress
            vsize = max(s.Misc_VirtualSize, s.SizeOfRawData)
            va_end = va_start + vsize
            raw = s.get_data() if s.SizeOfRawData > 0 else b""
            info = {
                "name": name,
                "va_start": va_start,
                "va_end": va_end,
                "raw": raw,
                "raw_end": va_start + len(raw),
            }
            self.sections.append(info)
            if name == ".text" or (self.text_sec is None and idx == 0):
                self.text_sec = info

        self.text_va = self.text_sec["va_start"]
        self.text_end = self.text_sec["va_end"]
        self.text_data = self.text_sec["raw"]
        self.text_raw_end = self.text_sec["raw_end"]
        self.md = Cs(CS_ARCH_X86, CS_MODE_32)
        self.md.detail = False

        # Cache all E8 rel32 call sites -> target VA for fast xref lookup
        self._call_xrefs = None
        # Cache all 4-byte LE values inside .text -> offsets for fast data xref lookup
        self._imm_index = None

    def sec_of(self, va):
        for s in self.sections:
            if s["va_start"] <= va < s["va_end"]:
                return s["name"]
        return None

    def is_in_image(self, val):
        return self.base <= val < self.end

    def is_in_text(self, va):
        return self.text_va <= va < self.text_raw_end

    def read_text(self, va, length):
        off = va - self.text_va
        if off < 0 or off >= len(self.text_data):
            return b""
        return self.text_data[off : off + length]

    def build_call_xrefs(self):
        if self._call_xrefs is not None:
            return self._call_xrefs
        d = self.text_data
        tva = self.text_va
        xrefs = defaultdict(list)
        pos = 0
        limit = len(d) - 5
        while True:
            i = d.find(b"\xE8", pos)
            if i == -1 or i > limit:
                break
            rel = struct.unpack_from("<i", d, i + 1)[0]
            tgt = (tva + i + 5 + rel) & 0xFFFFFFFF
            if self.text_va <= tgt < self.text_raw_end:
                xrefs[tgt].append(tva + i)
            pos = i + 1
        self._call_xrefs = xrefs
        return xrefs

    def find_data_xrefs(self, va, max_hits=40):
        """Find real .text instruction sites referencing `va` as a 4-byte LE operand."""
        pat = struct.pack("<I", va)
        d = self.text_data
        tva = self.text_va
        hits = []
        pos = 0
        while len(hits) < max_hits:
            i = d.find(pat, pos)
            if i == -1:
                break
            hit_va = tva + i
            # Verify hit is a real instruction operand using Capstone (try small backward offsets)
            valid_ins = None
            for back in (1, 2, 3, 4, 5, 6):
                start = i - back
                if start < 0:
                    continue
                for ins in self.md.disasm(d[start : i + 6], tva + start):
                    if ins.address <= hit_va < ins.address + ins.size:
                        if ins.address < hit_va and pat in ins.bytes:
                            valid_ins = (ins.address, ins.size, hit_va - ins.address)
                            break
                        break
                if valid_ins:
                    break
            if valid_ins:
                hits.append((valid_ins[0], valid_ins[1], hit_va))
            pos = i + 1
        return hits

    def disasm_mask_window(self, start_va, target_len):
        """
        Produce (sig_bytes, mask_bytes) for [start_va, start_va + target_len).
        Aligns Capstone decoding cleanly, masks rel32 call/jmp displacements,
        and masks 4-byte image VAs (including IGC.dll hook jumps in 0x10..0x15xxxxxx).
        Returns None if start_va is outside .text.
        """
        if not self.is_in_text(start_va):
            return None
        # Decode starting slightly earlier so mid-instruction hook targets stay synchronized
        pre_pad = 0
        if start_va - self.text_va >= 0x20:
            # Find an instruction boundary in [start_va - 0x20, start_va] that lands cleanly
            best_pad = 0
            for pad in (0, 1, 2, 3, 4, 5, 6, 7, 8):
                test_raw = self.read_text(start_va - pad, target_len + pad + 16)
                cnt = 0
                ok = False
                for ins in self.md.disasm(test_raw, start_va - pad):
                    cnt += 1
                    if ins.address >= start_va:
                        ok = True
                        break
                if ok and pad == 0:
                    # Prefer pad=0 ONLY if it doesn't look like a broken start on a function/instruction
                    best_pad = 0
                    break
                if ok and best_pad == 0:
                    best_pad = pad
            # If the very first byte at start_va is a mid-opcode continuation (e.g. 0x0F missing), test pad 1..4
            first_ins = list(self.md.disasm(self.read_text(start_va, 16), start_va))
            if not first_ins or (self.read_text(start_va - 1, 1) == b"\x0F" and self.read_text(start_va, 1)[0] in (0xB6, 0xB7, 0xBE, 0xBF, 0x80, 0x81, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89, 0x8C, 0x8D, 0x8E, 0x8F)):
                pre_pad = 1
            elif best_pad > 0 and self.read_text(start_va, 1) not in (b"\x55", b"\x53", b"\x56", b"\x57", b"\x8B", b"\x83", b"\x6A", b"\x68", b"\xE8", b"\xE9", b"\xA1"):
                pre_pad = best_pad

        decode_va = start_va - pre_pad
        raw = self.read_text(decode_va, pre_pad + target_len + 16)
        if len(raw) < pre_pad + target_len:
            return None

        mask = bytearray([1] * len(raw))  # 1 = keep literal byte, 0 = wildcard ??
        decoded_end = 0
        for ins in self.md.disasm(raw, decode_va):
            off = ins.address - decode_va
            if off >= pre_pad + target_len:
                break
            ib = ins.bytes
            isz = len(ib)
            decoded_end = off + isz

            # Relative 32-bit call/jmp/jcc
            if isz == 5 and ib[0] in (0xE8, 0xE9):
                for k in range(1, 5):
                    mask[off + k] = 0
            elif isz == 6 and ib[0] == 0x0F and 0x80 <= ib[1] <= 0x8F:
                for k in range(2, 6):
                    mask[off + k] = 0
            else:
                # Mask any 4-byte little-endian immediate/disp inside main.exe OR typical DLL hook range
                if isz >= 5:
                    for k in range(1, isz - 3):
                        val = struct.unpack_from("<I", ib, k)[0]
                        if self.is_in_image(val) or (0x10000000 <= val < 0x16000000):
                            for j in range(4):
                                mask[off + k + j] = 0
            if decoded_end >= pre_pad + target_len:
                break

        # Slice back to [start_va, start_va + final_len)
        slice_raw = raw[pre_pad:]
        slice_mask = mask[pre_pad:]
        rel_end = max(0, decoded_end - pre_pad)
        if rel_end < min(12, target_len):
            return None
        final_len = min(rel_end, target_len)

        # Secondary safety sweep: mask obvious unaligned A1/A3/68/E8/E9 4-byte VA/rel32 operands
        # (protects mid-instruction hook windows and IGC.dll-patched stubs)
        for k in range(0, max(0, final_len - 4)):
            op = slice_raw[k]
            if op in (0xA1, 0xA3, 0x68) and slice_mask[k] == 1:
                val = struct.unpack_from("<I", slice_raw, k + 1)[0]
                if self.is_in_image(val) or (0x10000000 <= val < 0x16000000):
                    for j in range(1, 5):
                        slice_mask[k + j] = 0
            elif op in (0xE8, 0xE9) and slice_mask[k] == 1 and k + 5 <= final_len:
                rel = struct.unpack_from("<i", slice_raw, k + 1)[0]
                tgt = (start_va + k + 5 + rel) & 0xFFFFFFFF
                if self.is_in_image(tgt) or (0x10000000 <= tgt < 0x16000000):
                    for j in range(1, 5):
                        slice_mask[k + j] = 0

        return slice_raw[:final_len], bytes(slice_mask[:final_len])

    def build_sig_and_check(self, start_va, target_len, force_mask_range=None):
        res = self.disasm_mask_window(start_va, target_len)
        if res is None:
            return None, 0
        raw, mask = res
        mask = bytearray(mask)
        if force_mask_range is not None:
            f_start, f_end = force_mask_range
            for k in range(max(0, f_start), min(len(mask), f_end)):
                mask[k] = 0
        # Trim trailing wildcards
        while len(mask) > 0 and mask[-1] == 0:
            mask.pop()
            raw = raw[:-1]
        if len(mask) < 6 or sum(mask) < 4:
            return None, 0
        sig_str = format_sig(raw, mask)
        matches = scan_sig(self.text_data, self.text_va, sig_str, max_hits=3)
        return sig_str, len(matches)


def format_sig(raw, mask):
    return " ".join(f"{b:02X}" if m else "??" for b, m in zip(raw, mask))


def parse_sig(sig_str):
    tokens = sig_str.strip().split()
    pat = bytearray()
    mask = bytearray()
    for t in tokens:
        if t in ("?", "??"):
            pat.append(0)
            mask.append(0)
        else:
            pat.append(int(t, 16))
            mask.append(1)
    return bytes(pat), bytes(mask)


def compile_sig_regex(sig_str):
    tokens = sig_str.strip().split()
    parts = []
    for t in tokens:
        if t in ("?", "??"):
            parts.append(b".")
        else:
            parts.append(re.escape(bytes([int(t, 16)])))
    return re.compile(b"".join(parts), re.S)


def scan_sig(data, base_va, sig_str, max_hits=16):
    """Fast scan using longest contiguous literal anchor + exact mask verification."""
    pat, mask = parse_sig(sig_str)
    sig_len = len(pat)
    if sig_len == 0 or sig_len > len(data):
        return []

    # Find longest contiguous literal run
    best_start, best_len = 0, 0
    cur_start, cur_len = 0, 0
    for i, m in enumerate(mask):
        if m:
            if cur_len == 0:
                cur_start = i
            cur_len += 1
            if cur_len > best_len:
                best_start, best_len = cur_start, cur_len
        else:
            cur_len = 0

    if best_len == 0:
        return []

    anchor = pat[best_start : best_start + best_len]
    # Precompute non-wildcard (offset, byte) pairs
    checks = [(i, pat[i]) for i in range(sig_len) if mask[i]]

    hits = []
    pos = 0
    limit = len(data) - sig_len
    while True:
        idx = data.find(anchor, pos)
        if idx == -1:
            break
        start = idx - best_start
        if 0 <= start <= limit:
            ok = True
            for off, bval in checks:
                if data[start + off] != bval:
                    ok = False
                    break
            if ok:
                hits.append(base_va + start)
                if len(hits) >= max_hits:
                    break
        pos = idx + 1
    return hits


def resolve_sig_entry(img, sig_entry):
    hits = scan_sig(img.text_data, img.text_va, sig_entry["sig"], max_hits=9)
    kind = sig_entry["kind"]
    out = []
    for h in hits:
        if kind == "code":
            out.append(h + sig_entry["offset"])
        elif kind == "xref_rel32":
            pos = h + sig_entry["rel_offset"]
            off = pos - img.text_va
            if 0 <= off <= len(img.text_data) - 4:
                rel = struct.unpack_from("<i", img.text_data, off)[0]
                target = (pos + 4 + rel) & 0xFFFFFFFF
                if img.is_in_text(target):
                    out.append(target)
        elif kind == "data_xref":
            pos = h + sig_entry["imm_offset"]
            off = pos - img.text_va
            if 0 <= off <= len(img.text_data) - 4:
                val = struct.unpack_from("<I", img.text_data, off)[0]
                if img.is_in_image(val):
                    out.append(val)
    return out


# ---------------------------------------------------------------------------
# Source scanning for main.exe VAs in ClientDLL
# ---------------------------------------------------------------------------
def strip_comments(text):
    """Strip C/C++ /* */ and // comments while preserving line count."""
    def repl(m):
        s = m.group(0)
        if s.startswith("/*"):
            return "\n" * s.count("\n")
        if s.startswith("//"):
            return ""
        return s
    pattern = re.compile(r'("(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|/\*.*?\*/|//[^\r\n]*)', re.S)
    return pattern.sub(repl, text)


def scan_clientdll_vas(src_dir, img):
    files = sorted(
        glob.glob(os.path.join(src_dir, "*.h"))
        + glob.glob(os.path.join(src_dir, "*.cpp"))
    )
    va_refs = defaultdict(list)
    for path in files:
        fname = os.path.basename(path)
        if fname in EXCLUDED_FILE_NAMES:
            continue
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            raw = f.read()
        clean = strip_comments(raw)
        for lno, line in enumerate(clean.splitlines(), 1):
            if not line.strip():
                continue
            for m in re.finditer(r"\b0x([0-9A-Fa-f]{6,8})\b", line):
                val = int(m.group(1), 16)
                if not (img.base + 0x1000 <= val < img.end):
                    continue
                if val in EXCLUDED_GLOBAL_VALS or (fname, val) in EXCLUDED_FILE_VALS:
                    continue
                sec = img.sec_of(val)
                if not sec:
                    continue
                sym = None
                md = re.match(r"\s*#define\s+(\w+)", line)
                if md:
                    sym = md.group(1)
                else:
                    mc = re.search(r"\b(\w+)\s*=\s*(?:\([^)]*\))?\s*0x" + m.group(1), line)
                    if mc:
                        sym = mc.group(1)
                va_refs[val].append({"file": fname, "line": lno, "sym": sym})
    return va_refs


# ---------------------------------------------------------------------------
# Signature generators
# ---------------------------------------------------------------------------
def make_code_sig_obj(img, va):
    """Build primary + backup signature list for a .text VA."""
    sigs = []
    # 1. Try progressive code signatures
    found_unique = False
    for back, total_len in CODE_WINDOWS:
        start_va = va - back
        if start_va < img.text_va:
            continue
        sig_str, count = img.build_sig_and_check(start_va, total_len)
        if sig_str and count == 1:
            sigs.append({
                "kind": "code",
                "sig": sig_str,
                "offset": back,
                "hits_src": 1,
            })
            found_unique = True
            break

    # If still not unique, record best wider window (even if multi-hit, for delta disambiguation)
    if not found_unique:
        for back, total_len in [(0, 48), (16, 80), (0, 32)]:
            start_va = va - back
            if start_va < img.text_va:
                continue
            sig_str, count = img.build_sig_and_check(start_va, total_len)
            if sig_str and 1 <= count <= 8:
                sigs.append({
                    "kind": "code",
                    "sig": sig_str,
                    "offset": back,
                    "hits_src": count,
                })
                break

    # 2. Try up to 2 unique E8 call-site xref signatures as backups (or primary fallback)
    call_xrefs = img.build_call_xrefs().get(va, [])
    if call_xrefs:
        # Spread across callers for diversity
        step = max(1, len(call_xrefs) // 6)
        tried = 0
        for cva in call_xrefs[::step]:
            if tried >= 2:
                break
            # Verify it's truly E8 rel32
            if img.read_text(cva, 1) != b"\xE8":
                continue
            for back, total_len in XREF_WINDOWS:
                start_va = cva - back
                if start_va < img.text_va:
                    continue
                sig_str, count = img.build_sig_and_check(
                    start_va, total_len, force_mask_range=(back + 1, back + 5)
                )
                if sig_str and count == 1:
                    sigs.append({
                        "kind": "xref_rel32",
                        "sig": sig_str,
                        "rel_offset": back + 1,
                        "hits_src": 1,
                    })
                    tried += 1
                    break
    return sigs


def make_data_xref_sigs(img, va, max_sigs=3):
    """Build up to `max_sigs` unique code xref signatures reading `va`."""
    hits = img.find_data_xrefs(va, max_hits=40)
    if not hits:
        return []
    sigs = []
    seen_funcs = set()
    for ins_va, ins_len, imm_va in hits:
        # Coarse function bucket to diversify call sites across different functions
        bucket = ins_va // 0x400
        if bucket in seen_funcs and len(hits) > max_sigs:
            continue
        imm_rel_in_ins = imm_va - ins_va
        for back, total_len in XREF_WINDOWS:
            start_va = ins_va - back
            if start_va < img.text_va:
                continue
            eff_len = max(total_len, back + ins_len + 8)
            sig_str, count = img.build_sig_and_check(
                start_va,
                eff_len,
                force_mask_range=(back + imm_rel_in_ins, back + imm_rel_in_ins + 4),
            )
            if sig_str and count == 1:
                sigs.append({
                    "kind": "data_xref",
                    "sig": sig_str,
                    "imm_offset": back + imm_rel_in_ins,
                    "hits_src": 1,
                })
                seen_funcs.add(bucket)
                break
        if len(sigs) >= max_sigs:
            break
    # If bucket filtering was too strict, allow same-region hits
    if not sigs:
        for ins_va, ins_len, imm_va in hits:
            imm_rel_in_ins = imm_va - ins_va
            for back, total_len in XREF_WINDOWS:
                start_va = ins_va - back
                if start_va < img.text_va:
                    continue
                eff_len = max(total_len, back + ins_len + 8)
                sig_str, count = img.build_sig_and_check(
                    start_va,
                    eff_len,
                    force_mask_range=(back + imm_rel_in_ins, back + imm_rel_in_ins + 4),
                )
                if sig_str and count == 1:
                    sigs.append({
                        "kind": "data_xref",
                        "sig": sig_str,
                        "imm_offset": back + imm_rel_in_ins,
                        "hits_src": 1,
                    })
                    break
            if len(sigs) >= max_sigs:
                break
    return sigs


# ---------------------------------------------------------------------------
# Subcommand: generate
# ---------------------------------------------------------------------------
def cmd_generate(args):
    img = PEImage(args.exe)
    print(f"[generate] Loaded {args.exe} (ImageBase=0x{img.base:08X}, .text=0x{img.text_va:08X}..0x{img.text_raw_end:08X})")
    va_refs = scan_clientdll_vas(args.src, img)
    print(f"[generate] Found {len(va_refs)} unique ClientDLL VAs to signature")

    entries = []
    stats = Counter()

    # Sort so earlier data VAs can act as derived anchors if needed
    for va in sorted(va_refs):
        refs = va_refs[va]
        sec = img.sec_of(va)
        entry = {
            "va": f"0x{va:08X}",
            "rva": f"0x{va - img.base:08X}",
            "section": sec,
            "refs": refs[:4],
            "ref_count": len(refs),
        }

        if sec == ".text" and img.is_in_text(va):
            entry["type"] = "code"
            entry["prologue"] = " ".join(f"{b:02X}" for b in img.read_text(va, 8))
            sigs = make_code_sig_obj(img, va)
            entry["sigs"] = sigs
            if any(s["hits_src"] == 1 for s in sigs):
                stats["code_unique"] += 1
            elif sigs:
                stats["code_multi"] += 1
            else:
                stats["code_failed"] += 1
        else:
            entry["type"] = "data"
            sigs = make_data_xref_sigs(img, va, max_sigs=3)
            if sigs:
                entry["sigs"] = sigs
                stats["data_xref"] += 1
            else:
                # Backward anchor search for derived struct/bss fields
                anchor_found = None
                for delta in range(1, 0x401):
                    cand = va - delta
                    asigs = make_data_xref_sigs(img, cand, max_sigs=2)
                    if asigs:
                        anchor_found = (cand, delta, asigs)
                        break
                if anchor_found:
                    cand, delta, asigs = anchor_found
                    entry["type"] = "derived_data"
                    entry["anchor_va"] = f"0x{cand:08X}"
                    entry["delta"] = delta
                    entry["sigs"] = asigs
                    stats["derived_data"] += 1
                else:
                    entry["sigs"] = []
                    stats["data_failed"] += 1

        entries.append(entry)

    # Special entries: .text scan bound in MainPatch.cpp & ModelLookup max-model const
    specials = [
        {
            "name": "MAINPATCH_TEXT_END",
            "type": "section_bound",
            "section": ".text",
            "bound": "raw_end_minus_3",
            "va": f"0x{MAINPATCH_TEXT_END_VAL:08X}",
            "refs": [{"file": "MainPatch.cpp", "line": 159, "sym": "dwAddr_end"}],
        },
        {
            "name": "MODELLOOKUP_RANGE_LAST",
            "type": "custom_const",
            "anchor_va": f"0x{MODELLOOKUP_CONST_VA:08X}",
            "size": 4,
            "src_value": struct.unpack("<I", img.read_text(MODELLOOKUP_CONST_VA, 4))[0],
            "refs": [{"file": "ModelLookup.cpp", "line": 30, "sym": "RangeLast[2]"}],
        },
    ]

    db = {
        "meta": {
            "version": args.version,
            "exe": os.path.basename(args.exe),
            "image_base": f"0x{img.base:08X}",
            "text_va_start": f"0x{img.text_va:08X}",
            "text_va_end": f"0x{img.text_raw_end:08X}",
            "generated_at": datetime.now(timezone.utc).isoformat(),
            "total_entries": len(entries),
            "stats": dict(stats),
        },
        "specials": specials,
        "entries": entries,
    }

    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as f:
        json.dump(db, f, indent=2)

    print(f"[generate] Wrote {args.out}")
    print(f"[generate] Stats: {dict(stats)} (total={len(entries)})")


# ---------------------------------------------------------------------------
# Subcommand: scan
# ---------------------------------------------------------------------------
def cmd_scan(args):
    with open(args.db, "r", encoding="utf-8") as f:
        db = json.load(f)

    img = PEImage(args.exe)
    print(f"[scan] DB version={db['meta']['version']} ({db['meta']['total_entries']} entries) -> target {args.exe}")
    print(f"[scan] Target ImageBase=0x{img.base:08X}, .text=0x{img.text_va:08X}..0x{img.text_raw_end:08X}")

    resolved = {}        # old_va_int -> new_va_int
    methods = {}         # old_va_int -> method str
    deferred_multi = []  # (entry, candidates_list)
    missing = []

    # Pass 1: primary, backup, consensus across xrefs, and derived anchors
    for entry in db["entries"]:
        old_va = int(entry["va"], 16)
        sigs = entry.get("sigs", [])
        etype = entry["type"]

        if etype == "derived_data":
            delta = entry["delta"]
            found_vals = []
            for s in sigs:
                hits = resolve_sig_entry(img, s)
                if len(hits) == 1:
                    found_vals.append(hits[0] + delta)
            if found_vals:
                top_val, top_cnt = Counter(found_vals).most_common(1)[0]
                resolved[old_va] = top_val
                methods[old_va] = "DERIVED"
            else:
                missing.append({"va": entry["va"], "type": etype, "refs": entry["refs"], "reason": "anchor_not_found"})
            continue

        if not sigs:
            missing.append({"va": entry["va"], "type": etype, "refs": entry["refs"], "reason": "no_sigs"})
            continue

        # Try primary first
        p_hits = resolve_sig_entry(img, sigs[0])
        if len(p_hits) == 1:
            resolved[old_va] = p_hits[0]
            methods[old_va] = "EXACT"
            continue

        # Try backups / xref consensus
        backup_singles = []
        all_candidates = list(p_hits)
        for s in sigs[1:]:
            hits = resolve_sig_entry(img, s)
            if len(hits) == 1:
                backup_singles.append(hits[0])
            elif 1 < len(hits) <= 8:
                all_candidates.extend(hits)

        if backup_singles:
            top_val, top_cnt = Counter(backup_singles).most_common(1)[0]
            resolved[old_va] = top_val
            methods[old_va] = "BACKUP"
            continue

        uniq_cands = sorted(set(all_candidates))
        if uniq_cands:
            deferred_multi.append((entry, uniq_cands))
        else:
            missing.append({"va": entry["va"], "type": etype, "refs": entry["refs"], "reason": "no_match"})

    # Pass 2: local VA-delta disambiguation for multi-hit entries
    ambiguous = []
    # Build sorted list of resolved pairs by section
    by_sec_resolved = defaultdict(list)
    for ova, nva in resolved.items():
        sec = img.sec_of(nva)
        if sec:
            by_sec_resolved[sec].append((ova, nva))
    for sec in by_sec_resolved:
        by_sec_resolved[sec].sort()

    for entry, cands in deferred_multi:
        old_va = int(entry["va"], 16)
        sec = entry["section"]
        neighbors_pool = by_sec_resolved.get(sec, [])
        # Pick up to 10 closest resolved neighbors by old_va
        near = sorted(neighbors_pool, key=lambda p: abs(p[0] - old_va))[:10]
        if near:
            deltas = sorted(p[1] - p[0] for p in near)
            med_delta = deltas[len(deltas) // 2]
            in_range = [c for c in cands if abs((c - old_va) - med_delta) <= 0x2000]
            if len(in_range) == 1:
                resolved[old_va] = in_range[0]
                methods[old_va] = "DELTA"
                continue
            elif len(in_range) > 1:
                # Filter by exact prologue match if code
                if entry.get("prologue"):
                    pro = bytes.fromhex(entry["prologue"])
                    pro_match = [c for c in in_range if img.read_text(c, len(pro)) == pro]
                    if len(pro_match) == 1:
                        resolved[old_va] = pro_match[0]
                        methods[old_va] = "DELTA"
                        continue
                # Closest to median delta only if clearly closer
                in_range.sort(key=lambda c: abs((c - old_va) - med_delta))
                d0 = abs((in_range[0] - old_va) - med_delta)
                d1 = abs((in_range[1] - old_va) - med_delta)
                if d0 < 0x100 and d1 - d0 > 0x200:
                    resolved[old_va] = in_range[0]
                    methods[old_va] = "DELTA"
                    continue
        ambiguous.append({
            "va": entry["va"],
            "type": entry["type"],
            "refs": entry["refs"],
            "candidates": [f"0x{c:08X}" for c in cands],
        })

    # Resolve specials
    special_results = {}
    for sp in db.get("specials", []):
        if sp["type"] == "section_bound" and sp["bound"] == "raw_end_minus_3":
            new_bound = img.text_raw_end - 3
            special_results[sp["name"]] = {
                "type": "section_bound",
                "old_va": sp["va"],
                "new_va": f"0x{new_bound:08X}",
                "refs": sp["refs"],
            }
        elif sp["type"] == "custom_const":
            anc = int(sp["anchor_va"], 16)
            if anc in resolved:
                new_anc = resolved[anc]
                raw = img.read_text(new_anc, sp["size"])
                if len(raw) == sp["size"]:
                    new_val = struct.unpack("<I", raw)[0]
                    special_results[sp["name"]] = {
                        "type": "custom_const",
                        "old_va": sp["anchor_va"],
                        "new_va": f"0x{new_anc:08X}",
                        "old_value": sp["src_value"],
                        "new_value": new_val,
                        "new_value_hex": f"0x{new_val:04X}",
                        "refs": sp["refs"],
                    }

    method_counts = Counter(methods.values())
    print("\n=== Scan Summary ===")
    print(f"  EXACT   : {method_counts['EXACT']}")
    print(f"  BACKUP  : {method_counts['BACKUP']}")
    print(f"  DERIVED : {method_counts['DERIVED']}")
    print(f"  DELTA   : {method_counts['DELTA']}")
    print(f"  TOTAL OK: {len(resolved)} / {len(db['entries'])} ({100.0 * len(resolved) / max(1, len(db['entries'])):.2f}%)")
    print(f"  AMBIG   : {len(ambiguous)}")
    print(f"  MISSING : {len(missing)}")

    if ambiguous:
        print("\n=== Ambiguous (first 15) ===")
        for item in ambiguous[:15]:
            r0 = item["refs"][0] if item["refs"] else {}
            print(f"  {item['va']} ({r0.get('file','')}:{r0.get('line','')} {r0.get('sym','')}) -> {item['candidates']}")
    if missing:
        print("\n=== Missing (first 15) ===")
        for item in missing[:15]:
            r0 = item["refs"][0] if item["refs"] else {}
            print(f"  {item['va']} ({item['reason']}) {r0.get('file','')}:{r0.get('line','')} {r0.get('sym','')}")

    print("\n=== Special Entries ===")
    for name, info in special_results.items():
        if info["type"] == "section_bound":
            print(f"  {name}: {info['old_va']} -> {info['new_va']}")
        elif info["type"] == "custom_const":
            print(f"  {name}: @ {info['old_va']}->{info['new_va']} value {info['old_value']} -> {info['new_value']} ({info['new_value_hex']})")

    # Optional ground-truth verification
    verify_stats = None
    if args.verify_map:
        with open(args.verify_map, "r", encoding="utf-8") as f:
            raw_map = json.load(f)
        # Support direct map OR inverted map (--invert-map)
        gt = {}
        for k, v in raw_map.items():
            ki = int(k, 16)
            vi = int(v, 16)
            if args.invert_map:
                gt[vi] = ki
            else:
                gt[ki] = vi
        correct = 0
        wrong = []
        not_in_gt = 0
        for ova, nva in resolved.items():
            if ova not in gt:
                not_in_gt += 1
                continue
            if gt[ova] == nva:
                correct += 1
            else:
                wrong.append({
                    "old_va": f"0x{ova:08X}",
                    "got": f"0x{nva:08X}",
                    "expected": f"0x{gt[ova]:08X}",
                    "method": methods[ova],
                })
        checked = correct + len(wrong)
        acc = 100.0 * correct / max(1, checked)
        verify_stats = {
            "checked": checked,
            "correct": correct,
            "wrong_count": len(wrong),
            "not_in_gt": not_in_gt,
            "accuracy_pct": round(acc, 3),
            "wrong": wrong,
        }
        print(f"\n=== Ground-Truth Verification ===")
        print(f"  Correct : {correct} / {checked} ({acc:.2f}%)")
        print(f"  Wrong   : {len(wrong)}")
        print(f"  Not inGT: {not_in_gt}")
        for w in wrong[:20]:
            print(f"    WRONG {w['old_va']} [{w['method']}]: got {w['got']} vs exp {w['expected']}")

    report = {
        "meta": {
            "db_version": db["meta"]["version"],
            "target_exe": os.path.basename(args.exe),
            "scanned_at": datetime.now(timezone.utc).isoformat(),
            "total_entries": len(db["entries"]),
            "resolved_count": len(resolved),
            "ambiguous_count": len(ambiguous),
            "missing_count": len(missing),
            "methods": dict(method_counts),
        },
        "resolved": {f"0x{k:08X}": f"0x{v:08X}" for k, v in sorted(resolved.items())},
        "methods": {f"0x{k:08X}": methods[k] for k in sorted(methods)},
        "specials": special_results,
        "ambiguous": ambiguous,
        "missing": missing,
    }
    if verify_stats is not None:
        report["verification"] = verify_stats

    if args.out:
        os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
        with open(args.out, "w", encoding="utf-8") as f:
            json.dump(report, f, indent=2)
        print(f"\n[scan] Report written to {args.out}")


# ---------------------------------------------------------------------------
# Subcommand: apply
# ---------------------------------------------------------------------------
def replace_code_tokens_on_line(line, repl_map):
    """Replace 0x[0-9A-Fa-f]{6,8} VAs ONLY outside comments and string literals."""
    count = 0
    tok_re = re.compile(r'("(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|/\*.*?\*/|//[^\r\n]*)')
    hex_re = re.compile(r"\b0x([0-9A-Fa-f]{6,8})\b")

    def sub_hex(m):
        nonlocal count
        raw_digits = m.group(1)
        val = int(raw_digits, 16)
        if val not in repl_map:
            return m.group(0)
        new_val = repl_map[val]
        if new_val == val:
            return m.group(0)
        count += 1
        # Preserve original hex width (e.g., 8 digits 0x00809783 vs 6 digits 0x809783)
        width = len(raw_digits)
        return f"0x{new_val:0{width}X}"

    parts = tok_re.split(line)
    for i in range(0, len(parts), 2):  # even indices = non-comment, non-string code
        parts[i] = hex_re.sub(sub_hex, parts[i])
    return "".join(parts), count


def cmd_apply(args):
    with open(args.report, "r", encoding="utf-8") as f:
        report = json.load(f)

    repl_map = {}
    for k, v in report["resolved"].items():
        ki, vi = int(k, 16), int(v, 16)
        if ki != vi:
            repl_map[ki] = vi

    # Include MainPatch.cpp section bound
    sp_bound = report.get("specials", {}).get("MAINPATCH_TEXT_END")
    bound_change = None
    if sp_bound and sp_bound["old_va"] != sp_bound["new_va"]:
        bound_change = (int(sp_bound["old_va"], 16), int(sp_bound["new_va"], 16))

    print(f"[apply] Mode: {'WRITE' if args.write else 'DRY-RUN'}")
    print(f"[apply] Changed VAs in report: {len(repl_map)}")
    if bound_change:
        print(f"[apply] MainPatch .text end bound: 0x{bound_change[0]:08X} -> 0x{bound_change[1]:08X}")

    sp_ml = report.get("specials", {}).get("MODELLOOKUP_RANGE_LAST")
    if sp_ml and sp_ml["old_value"] != sp_ml["new_value"]:
        print(
            f"[apply] NOTE (manual check): ModelLookup.cpp RangeLast[2] "
            f"{sp_ml['old_value']} -> {sp_ml['new_value']} ({sp_ml['new_value_hex']})"
        )

    files = sorted(
        glob.glob(os.path.join(args.src, "*.h"))
        + glob.glob(os.path.join(args.src, "*.cpp"))
    )
    total_files_changed = 0
    total_repls = 0

    for path in files:
        fname = os.path.basename(path)
        if fname in EXCLUDED_FILE_NAMES:
            continue
        file_map = dict(repl_map)
        if fname == "MainPatch.cpp" and bound_change:
            file_map[bound_change[0]] = bound_change[1]

        with open(path, "rb") as f:
            raw_bytes = f.read()
        try:
            text = raw_bytes.decode("utf-8")
            enc = "utf-8"
        except UnicodeDecodeError:
            text = raw_bytes.decode("latin1")
            enc = "latin1"

        lines = text.splitlines(keepends=True)
        new_lines = []
        f_count = 0
        for line in lines:
            nl, c = replace_code_tokens_on_line(line, file_map)
            new_lines.append(nl)
            f_count += c

        if f_count > 0:
            total_files_changed += 1
            total_repls += f_count
            print(f"  {fname:30s}: {f_count:4d} replacements")
            if args.write:
                with open(path, "wb") as f:
                    f.write("".join(new_lines).encode(enc))

    print(f"[apply] Summary: {total_repls} replacements in {total_files_changed} files")


# ---------------------------------------------------------------------------
# Subcommand: make-sig
# ---------------------------------------------------------------------------
def cmd_make_sig(args):
    img = PEImage(args.exe)
    va = int(args.va, 16)
    sec = img.sec_of(va)
    print(f"[make-sig] Target VA=0x{va:08X} (RVA=0x{va - img.base:08X}, section={sec})")

    if sec == ".text" and img.is_in_text(va):
        sigs = make_code_sig_obj(img, va)
        if not sigs:
            print("  No signature found.")
            return
        for idx, s in enumerate(sigs):
            print(f"  [{idx}] kind={s['kind']} hits={s['hits_src']} offset={s.get('offset', s.get('rel_offset'))}")
            print(f"      {s['sig']}")
    else:
        sigs = make_data_xref_sigs(img, va, max_sigs=3)
        if sigs:
            for idx, s in enumerate(sigs):
                print(f"  [{idx}] kind={s['kind']} hits={s['hits_src']} imm_offset={s['imm_offset']}")
                print(f"      {s['sig']}")
        else:
            print("  No direct .text xref found; searching backward for derived anchor...")
            for delta in range(1, 0x401):
                asigs = make_data_xref_sigs(img, va - delta, max_sigs=2)
                if asigs:
                    print(f"  Derived anchor: 0x{va - delta:08X} + 0x{delta:X}")
                    for idx, s in enumerate(asigs):
                        print(f"  [{idx}] kind={s['kind']} imm_offset={s['imm_offset']}")
                        print(f"      {s['sig']}")
                    return
            print("  No anchor found within -0x400 bytes.")


# ---------------------------------------------------------------------------
# Subcommand: opcodes
# ---------------------------------------------------------------------------
def find_callers(img, fn_va):
    return img.build_call_xrefs().get(fn_va, [])


def scan_head_inits(img, init_va):
    """Return list of (call_va, ctype, head) for callers of CStreamPacketEngine::Init."""
    callers = find_callers(img, init_va)
    out = []
    for cva in callers:
        raw = img.read_text(cva - 16, 16)
        insns = list(img.md.disasm(raw, cva - 16))
        pushes = [x for x in insns[-5:] if x.mnemonic == "push"]
        ctype = None
        head = None
        if len(pushes) >= 2:
            try:
                ctype = int(pushes[-2].op_str, 0) if pushes[-2].op_str.startswith(("0x",)) or pushes[-2].op_str.isdigit() else None
            except ValueError:
                pass
            try:
                head = int(pushes[-1].op_str, 0) if pushes[-1].op_str.startswith(("0x",)) or pushes[-1].op_str.isdigit() else None
            except ValueError:
                pass
        # Note: push head; push ctype; lea ecx; call Init -> pushes[-1] is ctype, pushes[-2] is head
        out.append((cva, pushes[-1].op_str if pushes else "?", pushes[-2].op_str if len(pushes) >= 2 else "?"))
    return out


def parse_setheadsub_callers(img, fn_va):
    callers = find_callers(img, fn_va)
    out = []
    for cva in callers:
        raw = img.read_text(cva - 16, 16)
        insns = list(img.md.disasm(raw, cva - 16))
        pushes = [x for x in insns if x.mnemonic == "push"]
        val = None
        if pushes:
            s = pushes[-1].op_str.strip()
            try:
                val = int(s, 0)
            except ValueError:
                pass
        if val is not None and val > 0xFF:
            out.append((cva, val >> 8, val & 0xFF))
        else:
            out.append((cva, val, None))
    return out


def cmd_opcodes(args):
    old_img = PEImage(args.old)
    new_img = PEImage(args.new)
    report = {"old": os.path.basename(args.old), "new": os.path.basename(args.new), "checks": {}}

    # 1. CStreamPacketEngine::Init callers
    o_init = scan_sig(old_img.text_data, old_img.text_va, OPCODE_ANCHORS["cstream_init"], max_hits=3)
    n_init = scan_sig(new_img.text_data, new_img.text_va, OPCODE_ANCHORS["cstream_init"], max_hits=3)
    print(f"[opcodes] CStreamPacketEngine::Init: old={[hex(x) for x in o_init]} new={[hex(x) for x in n_init]}")
    if len(o_init) == 1 and len(n_init) == 1:
        oc = scan_head_inits(old_img, o_init[0])
        nc = scan_head_inits(new_img, n_init[0])
        changed = []
        if len(oc) == len(nc):
            for idx, (o_row, n_row) in enumerate(zip(oc, nc)):
                if o_row[2] != n_row[2] or o_row[1] != n_row[1]:
                    changed.append({"idx": idx, "old": f"{o_row[1]}:{o_row[2]}", "new": f"{n_row[1]}:{n_row[2]}"})
        print(f"  Init callers: old={len(oc)} new={len(nc)} head_diffs={len(changed)}")
        for c in changed[:15]:
            print(f"    [{c['idx']}] {c['old']} -> {c['new']}")
        report["checks"]["cstream_init"] = {
            "old_va": hex(o_init[0]),
            "new_va": hex(n_init[0]),
            "old_count": len(oc),
            "new_count": len(nc),
            "head_diffs": len(changed),
            "sample_diffs": changed[:30],
        }

    # 2. SetHeadSub callers (PacketStruct ctors)
    o_shs = scan_sig(old_img.text_data, old_img.text_va, OPCODE_ANCHORS["set_head_sub"], max_hits=3)
    n_shs = scan_sig(new_img.text_data, new_img.text_va, OPCODE_ANCHORS["set_head_sub"], max_hits=3)
    print(f"[opcodes] SetHeadSub: old={[hex(x) for x in o_shs]} new={[hex(x) for x in n_shs]}")
    if len(o_shs) == 1 and len(n_shs) == 1:
        oc = parse_setheadsub_callers(old_img, o_shs[0])
        nc = parse_setheadsub_callers(new_img, n_shs[0])
        changed = []
        if len(oc) == len(nc):
            for idx, (o_row, n_row) in enumerate(zip(oc, nc)):
                if (o_row[1], o_row[2]) != (n_row[1], n_row[2]):
                    changed.append({
                        "idx": idx,
                        "old": f"0x{o_row[1]:02X}:0x{o_row[2]:02X}" if o_row[1] is not None and o_row[2] is not None else str(o_row[1:]),
                        "new": f"0x{n_row[1]:02X}:0x{n_row[2]:02X}" if n_row[1] is not None and n_row[2] is not None else str(n_row[1:]),
                    })
        print(f"  SetHeadSub callers: old={len(oc)} new={len(nc)} diffs={len(changed)}")
        for c in changed[:15]:
            print(f"    [{c['idx']}] {c['old']} -> {c['new']}")
        report["checks"]["set_head_sub"] = {
            "old_va": hex(o_shs[0]),
            "new_va": hex(n_shs[0]),
            "old_count": len(oc),
            "new_count": len(nc),
            "diffs": len(changed),
            "sample_diffs": changed[:30],
        }

    # 3. ProtocolCore S2C headcode jump table comparison (direct table, 0x00..0xFD)
    def find_s2c_switch(img):
        pat = "8B 45 08 89 85 ?? ?? FF FF 81 BD ?? ?? FF FF FD 00 00 00 0F 87 ?? ?? ?? ?? 8B 85 ?? ?? FF FF FF 24 85 ?? ?? ?? ??"
        hits = scan_sig(img.text_data, img.text_va, pat, max_hits=4)
        for h in hits:
            off = h - img.text_va
            def_rel = struct.unpack_from("<i", img.text_data, off + 21)[0]
            def_va = h + 25 + def_rel
            jmp_va = struct.unpack_from("<I", img.text_data, off + 34)[0]
            if img.is_in_text(jmp_va):
                jt_raw = img.read_text(jmp_va, 0xFE * 4)
                if len(jt_raw) < 0xFE * 4:
                    continue
                jt = [struct.unpack_from("<I", jt_raw, k * 4)[0] for k in range(0xFE)]
                cases = {}
                for bval, tgt in enumerate(jt):
                    if tgt != def_va:
                        cases[bval] = tgt
                if len(cases) >= 100:
                    return h, cases
        return None

    o_sw = find_s2c_switch(old_img)
    n_sw = find_s2c_switch(new_img)
    if o_sw and n_sw:
        oh, ocases = o_sw
        nh, ncases = n_sw
        o_ord = sorted((va, k) for k, va in ocases.items())
        n_ord = sorted((va, k) for k, va in ncases.items())
        s2c_diffs = []
        if len(o_ord) == len(n_ord):
            for (ova, ok), (nva, nk) in zip(o_ord, n_ord):
                if ok != nk:
                    s2c_diffs.append({"old": f"0x{ok:02X}", "new": f"0x{nk:02X}"})
        print(f"[opcodes] S2C ProtocolCore switch: old={hex(oh)} ({len(ocases)} heads) new={hex(nh)} ({len(ncases)} heads) order_diffs={len(s2c_diffs)}")
        for c in s2c_diffs[:15]:
            print(f"    {c['old']} -> {c['new']}")
        report["checks"]["s2c_switch"] = {
            "old_va": hex(oh),
            "new_va": hex(nh),
            "old_count": len(ocases),
            "new_count": len(ncases),
            "order_diffs": len(s2c_diffs),
            "sample_diffs": s2c_diffs[:30],
        }
    else:
        print(f"[opcodes] S2C ProtocolCore switch not matched directly (old={bool(o_sw)}, new={bool(n_sw)})")

    if args.out:
        os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
        with open(args.out, "w", encoding="utf-8") as f:
            json.dump(report, f, indent=2)
        print(f"[opcodes] Report written to {args.out}")


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------
def main():
    p = argparse.ArgumentParser(description="MU Online main.exe x86-32 SigMaker & Offset Updater")
    sub = p.add_subparsers(dest="cmd", required=True)

    g = sub.add_parser("generate", help="Generate MainSigDB.json from ClientDLL sources and unpacked_main.exe")
    g.add_argument("--exe", default=r"MuClient\unpacked_main.exe")
    g.add_argument("--src", default=r"zSources\ClientDLL")
    g.add_argument("--version", required=True)
    g.add_argument("--out", default=r"Tools\MainSigDB.json")
    g.set_defaults(func=cmd_generate)

    s = sub.add_parser("scan", help="Scan a target unpacked_main.exe using MainSigDB.json")
    s.add_argument("--db", default=r"Tools\MainSigDB.json")
    s.add_argument("--exe", default=r"MuClient\unpacked_main.exe")
    s.add_argument("--out", default=r"Tools\offset_report.json")
    s.add_argument("--verify-map", default=None, help="Optional JSON ground-truth map to verify accuracy")
    s.add_argument("--invert-map", action="store_true", help="Invert key/value of --verify-map")
    s.set_defaults(func=cmd_scan)

    a = sub.add_parser("apply", help="Preview or apply resolved offsets to ClientDLL sources")
    a.add_argument("--report", default=r"Tools\offset_report.json")
    a.add_argument("--src", default=r"zSources\ClientDLL")
    a.add_argument("--write", action="store_true", help="Write changes to disk (default is dry-run)")
    a.set_defaults(func=cmd_apply)

    m = sub.add_parser("make-sig", help="Generate unique signature(s) for a single VA")
    m.add_argument("--exe", default=r"MuClient\unpacked_main.exe")
    m.add_argument("--va", required=True)
    m.set_defaults(func=cmd_make_sig)

    o = sub.add_parser("opcodes", help="Compare S2C/C2S opcodes between two unpacked_main.exe binaries")
    o.add_argument("--old", required=True)
    o.add_argument("--new", required=True)
    o.add_argument("--out", default=None)
    o.set_defaults(func=cmd_opcodes)

    args = p.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
