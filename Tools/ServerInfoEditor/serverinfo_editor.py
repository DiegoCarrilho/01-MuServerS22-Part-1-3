#!/usr/bin/env python3
"""Editor visual e CLI para arquivos ServerInfo.bmd (e .bmd XML) do MU Online S22."""

from __future__ import annotations

import argparse
import os
import re
import shutil
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

# Chave XOR de 32 bytes de zSources/ClientDLL/ServerInfo.cpp (g_btBMDKey)
BMD_XOR_KEY = bytes([
    0x3E, 0xE2, 0x99, 0x90, 0xB7, 0x2D, 0xD7, 0xB5,
    0xE8, 0x85, 0xE0, 0x07, 0x91, 0x93, 0x4E, 0x02,
    0x37, 0x9D, 0xB3, 0x39, 0x8F, 0x4A, 0xE1, 0x09,
    0x2D, 0x32, 0xA1, 0xB8, 0xCB, 0x9F, 0x12, 0xE1,
])

TAG_ATTR_RE = re.compile(r'([A-Za-z_][\w:.-]*)\s*=\s*"([^"]*)"')
OPEN_TAG_RE = re.compile(r'<[^!?/][^>]*?(?:"[^"]*"[^>]*?)*>')

KNOWN_TAGS = (
    "ServerInfo",
    "Connection",
    "Main",
    "ScreenShot",
    "Launcher",
    "Runner",
    "Dashboard",
    "BattleCore",
    "Reconnect",
)

SECRET_FIELDS = {
    ("ServerInfo", "Password"),
    ("Main", "LangMPRPassword"),
}


def xor_bmd(data: bytes) -> bytes:
    """Codifica ou decodifica bytes usando o XOR ciclico de 32 bytes."""
    key = BMD_XOR_KEY
    return bytes(b ^ key[i & 0x1F] for i, b in enumerate(data))


def find_default_bmd() -> Optional[Path]:
    """Localiza MuClient/Data/Local/ServerInfo.bmd a partir do script ou CWD."""
    candidates = [
        Path(__file__).resolve().parent.parent.parent / "MuClient" / "Data" / "Local" / "ServerInfo.bmd",
        Path.cwd() / "MuClient" / "Data" / "Local" / "ServerInfo.bmd",
        Path.cwd() / "Data" / "Local" / "ServerInfo.bmd",
        Path.cwd() / "ServerInfo.bmd",
    ]
    for path in candidates:
        if path.is_file():
            return path
    return None


def _compile_tag_re(tag_name: str) -> re.Pattern[str]:
    return re.compile(rf'(<{re.escape(tag_name)}\b)((?:[^>"]|"[^"]*")*?)(\s*/?>)')


def parse_xml_tags(xml_text: str) -> Dict[str, Dict[str, str]]:
    """Extrai atributos das tags conhecidas preservando '&' e '>' literais."""
    result: Dict[str, Dict[str, str]] = {}
    for tag in KNOWN_TAGS:
        pattern = _compile_tag_re(tag)
        m = pattern.search(xml_text)
        if not m:
            continue
        attrs_text = m.group(2)
        attrs: Dict[str, str] = {}
        for am in TAG_ATTR_RE.finditer(attrs_text):
            attrs[am.group(1)] = am.group(2)
        result[tag] = attrs
    return result


def update_xml_attribute(xml_text: str, tag_name: str, attr_name: str, new_value: str) -> str:
    """Atualiza ou insere um atributo em uma tag preservando formatacao e CRLF."""
    if '"' in new_value:
        raise ValueError(f'Valor de {tag_name}.{attr_name} nao pode conter aspas duplas (").')
    if "\r" in new_value or "\n" in new_value:
        raise ValueError(f"Valor de {tag_name}.{attr_name} nao pode conter quebra de linha.")

    pattern = _compile_tag_re(tag_name)
    m = pattern.search(xml_text)
    if not m:
        raise ValueError(f"Tag <{tag_name}> nao encontrada no XML.")

    prefix, attrs_text, suffix = m.group(1), m.group(2), m.group(3)
    attr_re = re.compile(rf'(\b{re.escape(attr_name)}\s*=\s*)"([^"]*)"')
    am = attr_re.search(attrs_text)
    if am:
        new_attrs = (
            attrs_text[:am.start()]
            + am.group(1)
            + f'"{new_value}"'
            + attrs_text[am.end():]
        )
    else:
        sep = "" if (not attrs_text or attrs_text.endswith((" ", "\t"))) else " "
        new_attrs = f'{attrs_text}{sep}{attr_name}="{new_value}"'

    replacement = f"{prefix}{new_attrs}{suffix}"
    return xml_text[:m.start()] + replacement + xml_text[m.end():]


def validate_xml_text(xml_text: str, require_serverinfo: bool = True) -> List[str]:
    """Valida regras basicas do XML e retorna lista de avisos (lanca ValueError em erro fatal)."""
    stripped = xml_text.strip()
    if not stripped:
        raise ValueError("O conteudo XML esta vazio.")

    # Verificar se ha comentarios dentro de tags XML
    for m in re.finditer(r'<[^!?/][^>]*(?:"[^"]*"[^>]*)*>', xml_text):
        if "<!--" in m.group(0):
            raise ValueError("Comentario XML detectado dentro de uma tag (<... <!-- ...>). Remova-o.")

    warnings: List[str] = []
    if require_serverinfo and ("<ServerInfo" in xml_text or "</ServerInfo>" in xml_text):
        if "<ServerInfo" not in xml_text or "</ServerInfo>" not in xml_text:
            raise ValueError("Tag raiz <ServerInfo>...</ServerInfo> incompleta.")

        tags = parse_xml_tags(xml_text)
        launcher_on = tags.get("Launcher", {}).get("Enabled", "0") == "1"
        runner_on = tags.get("Runner", {}).get("Enabled", "0") == "1"
        if launcher_on and runner_on:
            raise ValueError(
                "Launcher.Enabled=1 e Runner.Enabled=1 nao podem ficar ativos ao mesmo tempo "
                "(a IGC.dll encerra o cliente com erro)."
            )

        serial = tags.get("Connection", {}).get("Serial", "")
        if serial and len(serial) != 16:
            warnings.append(f"Serial tem {len(serial)} caracteres (padrao esperado: 16).")

        win_name = tags.get("Main", {}).get("GameWindowName", "")
        if len(win_name) > 63:
            warnings.append(f"GameWindowName tem {len(win_name)} caracteres (limite de buffer no cliente: 63).")

    return warnings


def read_bmd_text(path: Path) -> str:
    raw = path.read_bytes()
    dec = xor_bmd(raw)
    try:
        return dec.decode("utf-8")
    except UnicodeDecodeError:
        return dec.decode("latin1")


def write_bmd_text(path: Path, xml_text: str, create_backup: bool = True) -> Path:
    if create_backup and path.is_file():
        bak_path = path.with_name(path.name + ".bak")
        shutil.copy2(path, bak_path)
    raw = xor_bmd(xml_text.encode("utf-8"))
    path.write_bytes(raw)
    return path


def mask_secret(val: str) -> str:
    if not val:
        return "(vazio)"
    if len(val) <= 4:
        return "*" * len(val)
    return val[:2] + ("*" * (len(val) - 4)) + val[-2:]


def run_cli(args: argparse.Namespace) -> int:
    if args.decode:
        src = Path(args.decode)
        xml_text = read_bmd_text(src)
        if args.output:
            Path(args.output).write_bytes(xml_text.encode("utf-8"))
            print(f"Decodificado: {src} -> {args.output} ({len(xml_text.encode('utf-8'))} bytes)")
        else:
            sys.stdout.write(xml_text)
        return 0

    if args.encode:
        src = Path(args.encode)
        out = Path(args.output) if args.output else src.with_suffix(".bmd")
        xml_text = src.read_bytes().decode("utf-8")
        warnings = validate_xml_text(xml_text, require_serverinfo=False)
        for w in warnings:
            print(f"[AVISO] {w}", file=sys.stderr)
        write_bmd_text(out, xml_text, create_backup=not args.no_backup)
        print(f"Codificado: {src} -> {out} ({out.stat().st_size} bytes)")
        return 0

    if args.show:
        src = Path(args.show)
        xml_text = read_bmd_text(src)
        tags = parse_xml_tags(xml_text)
        print(f"Arquivo: {src} ({src.stat().st_size} bytes)")
        for tag in KNOWN_TAGS:
            attrs = tags.get(tag)
            if not attrs:
                continue
            print(f"[{tag}]")
            for k, v in attrs.items():
                shown = v if (args.show_secrets or (tag, k) not in SECRET_FIELDS) else mask_secret(v)
                print(f"  {k} = {shown}")
        return 0

    if args.set_pairs:
        pairs = list(args.set_pairs)
        target = Path(args.bmd_file) if args.bmd_file else None
        if target is None and pairs and "=" not in pairs[0] and Path(pairs[0]).exists():
            target = Path(pairs.pop(0))
        if target is None:
            target = find_default_bmd()
        if not target or not target.is_file():
            print("Erro: informe o arquivo .bmd alvo para --set.", file=sys.stderr)
            return 2
        if not pairs:
            print("Erro: informe ao menos um par Tag.Atributo=Valor para --set.", file=sys.stderr)
            return 2

        xml_text = read_bmd_text(target)
        for expr in pairs:
            if "=" not in expr or "." not in expr.split("=", 1)[0]:
                print(f"Erro: formato invalido '{expr}'. Use Tag.Atributo=Valor.", file=sys.stderr)
                return 2
            left, value = expr.split("=", 1)
            tag_name, attr_name = left.split(".", 1)
            xml_text = update_xml_attribute(xml_text, tag_name.strip(), attr_name.strip(), value)

        warnings = validate_xml_text(xml_text, require_serverinfo="<ServerInfo" in xml_text)
        for w in warnings:
            print(f"[AVISO] {w}", file=sys.stderr)

        write_bmd_text(target, xml_text, create_backup=not args.no_backup)
        print(f"Atualizado: {target} ({target.stat().st_size} bytes)")
        return 0

    return -1


# ---------------------------------------------------------------------------
# Interface Grafica (tkinter / ttk)
# ---------------------------------------------------------------------------


def launch_gui(initial_path: Optional[Path] = None) -> None:
    import tkinter as tk
    from tkinter import filedialog, messagebox, ttk

    class ServerInfoEditorApp:
        def __init__(self, root: tk.Tk, start_file: Optional[Path]) -> None:
            self.root = root
            self.root.title("ServerInfo.bmd Editor - MU Online S22")
            self.root.geometry("860x680")
            self.root.minsize(760, 560)

            self.current_path: Optional[Path] = None
            self.raw_xml_text: str = ""
            self.syncing: bool = False
            self.last_tab_index: int = 0

            self.backup_var = tk.BooleanVar(value=True)
            self.show_secrets_var = tk.BooleanVar(value=False)
            self.status_var = tk.StringVar(value="Pronto.")
            self.title_preview_var = tk.StringVar(value="Previa: - Powered by IGCN")
            self.title_len_var = tk.StringVar(value="0/63 chars")

            # Mapeamento (Tag, Attr) -> tk.Variable
            self.field_vars: Dict[Tuple[str, str], tk.Variable] = {}
            self.secret_entries: List[ttk.Entry] = []

            self._build_ui()
            self._bind_shortcuts()

            target = start_file if (start_file and start_file.is_file()) else find_default_bmd()
            if target is not None:
                self.load_bmd(target)

        def _build_ui(self) -> None:
            # Barra superior de botoes
            toolbar = ttk.Frame(self.root, padding=(10, 8))
            toolbar.pack(fill="x")

            ttk.Button(toolbar, text="Abrir .bmd", command=self.on_open_bmd).pack(side="left", padx=(0, 6))
            ttk.Button(toolbar, text="Salvar .bmd (Ctrl+S)", command=self.on_save_bmd).pack(side="left", padx=(0, 6))
            ttk.Button(toolbar, text="Exportar .xml", command=self.on_export_xml).pack(side="left", padx=(0, 6))
            ttk.Button(toolbar, text="Importar .xml", command=self.on_import_xml).pack(side="left", padx=(0, 6))
            ttk.Button(toolbar, text="Recarregar", command=self.on_reload).pack(side="left", padx=(0, 12))

            ttk.Checkbutton(toolbar, text="Backup (.bak)", variable=self.backup_var).pack(side="left", padx=(0, 10))
            ttk.Checkbutton(
                toolbar,
                text="Mostrar senhas",
                variable=self.show_secrets_var,
                command=self._toggle_secrets,
            ).pack(side="left")

            # Caminho do arquivo atual
            path_bar = ttk.Frame(self.root, padding=(10, 0, 10, 6))
            path_bar.pack(fill="x")
            ttk.Label(path_bar, text="Arquivo:").pack(side="left")
            self.path_label_var = tk.StringVar(value="(nenhum arquivo aberto)")
            ttk.Entry(path_bar, textvariable=self.path_label_var, state="readonly").pack(
                side="left", fill="x", expand=True, padx=(6, 0)
            )

            # Notebook (Aba Visual / Aba XML bruto)
            self.notebook = ttk.Notebook(self.root)
            self.notebook.pack(fill="both", expand=True, padx=10, pady=(0, 6))
            self.notebook.bind("<<NotebookTabChanged>>", self.on_tab_changed)

            self.visual_tab = ttk.Frame(self.notebook)
            self.xml_tab = ttk.Frame(self.notebook)
            self.notebook.add(self.visual_tab, text="Editor Visual (ServerInfo)")
            self.notebook.add(self.xml_tab, text="XML Decodificado (Direto)")

            self._build_visual_tab()
            self._build_xml_tab()

            # Barra de status
            status_bar = ttk.Frame(self.root, relief="sunken", padding=(8, 4))
            status_bar.pack(fill="x", side="bottom")
            ttk.Label(status_bar, textvariable=self.status_var).pack(side="left")

        def _build_visual_tab(self) -> None:
            canvas = tk.Canvas(self.visual_tab, highlightthickness=0)
            vscroll = ttk.Scrollbar(self.visual_tab, orient="vertical", command=canvas.yview)
            inner = ttk.Frame(canvas, padding=10)

            inner.bind("<Configure>", lambda _e: canvas.configure(scrollregion=canvas.bbox("all")))
            win_id = canvas.create_window((0, 0), window=inner, anchor="nw")
            canvas.bind("<Configure>", lambda e: canvas.itemconfigure(win_id, width=e.width))
            canvas.configure(yscrollcommand=vscroll.set)

            canvas.pack(side="left", fill="both", expand=True)
            vscroll.pack(side="right", fill="y")

            # Mousewheel scroll
            def _on_wheel(event: tk.Event) -> None:
                canvas.yview_scroll(int(-1 * (event.delta / 120)), "units")

            canvas.bind_all("<MouseWheel>", _on_wheel)

            # 1. Janela e Main (destaque para titulo da janela)
            main_grp = ttk.LabelFrame(inner, text="Janela e Main (<Main>)", padding=10)
            main_grp.pack(fill="x", pady=(0, 8))
            main_grp.columnconfigure(1, weight=1)

            win_var = self._add_entry(main_grp, 0, "Main", "GameWindowName", "Titulo da Janela (GameWindowName):")
            win_var.trace_add("write", lambda *_: self._update_title_preview())

            preview_row = ttk.Frame(main_grp)
            preview_row.grid(row=1, column=1, columnspan=2, sticky="ew", pady=(0, 6))
            ttk.Label(preview_row, textvariable=self.title_preview_var, foreground="#1f4e79").pack(side="left")
            ttk.Label(preview_row, textvariable=self.title_len_var).pack(side="right")

            self._add_entry(main_grp, 2, "Main", "LangMPRPassword", "LangMPRPassword:", secret=True)

            checks_row = ttk.Frame(main_grp)
            checks_row.grid(row=3, column=0, columnspan=3, sticky="w", pady=(4, 0))
            self._add_check(checks_row, "Main", "BlockVirtualMachine", "BlockVirtualMachine").pack(side="left", padx=(0, 14))
            self._add_check(checks_row, "Main", "ExitWindowEnable", "Confirmar ao fechar (ExitWindowEnable)").pack(side="left", padx=(0, 14))
            self._add_check(checks_row, "Main", "PerformanceMode", "PerformanceMode").pack(side="left")

            # 2. Conexao
            conn_grp = ttk.LabelFrame(inner, text="Conexao (<Connection>)", padding=10)
            conn_grp.pack(fill="x", pady=(0, 8))
            conn_grp.columnconfigure(1, weight=1)
            conn_grp.columnconfigure(3, weight=1)

            self._add_entry_grid(conn_grp, 0, 0, "Connection", "IP", "IP:")
            self._add_entry_grid(conn_grp, 0, 2, "Connection", "Port", "Porta:")
            self._add_entry_grid(conn_grp, 1, 0, "Connection", "Version", "Version (ex: 1.01.15):")
            self._add_entry_grid(conn_grp, 1, 2, "Connection", "Serial", "Serial (16 chars):")

            # 3. Geral / ScreenShot / BattleCore / Reconnect
            misc_grp = ttk.LabelFrame(inner, text="Geral (<ServerInfo>, <ScreenShot>, <BattleCore>, <Reconnect>)", padding=10)
            misc_grp.pack(fill="x", pady=(0, 8))
            misc_grp.columnconfigure(1, weight=1)
            misc_grp.columnconfigure(3, weight=1)

            self._add_entry_grid(misc_grp, 0, 0, "ServerInfo", "Password", "ServerInfo Password:", secret=True)
            self._add_entry_grid(misc_grp, 0, 2, "ScreenShot", "Path", "Pasta ScreenShot:")
            self._add_entry_grid(misc_grp, 1, 0, "BattleCore", "LauncherExeName", "BattleCore Exe:")
            self._add_entry_grid(misc_grp, 1, 2, "Reconnect", "MaxTime", "Reconnect MaxTime (s):")

            # 4. Launcher e Runner
            lr_grp = ttk.LabelFrame(inner, text="Launcher e Runner (<Launcher>, <Runner>)", padding=10)
            lr_grp.pack(fill="x", pady=(0, 8))
            lr_grp.columnconfigure(2, weight=1)

            self._add_check(lr_grp, "Launcher", "Enabled", "Launcher Enabled").grid(row=0, column=0, sticky="w", padx=(0, 10))
            ttk.Label(lr_grp, text="Launcher Exe:").grid(row=0, column=1, sticky="w", padx=(0, 6))
            self._add_raw_entry(lr_grp, "Launcher", "ExeName").grid(row=0, column=2, sticky="ew", pady=2)

            self._add_check(lr_grp, "Runner", "Enabled", "Runner Enabled").grid(row=1, column=0, sticky="w", padx=(0, 10))
            ttk.Label(lr_grp, text="Runner Exe:").grid(row=1, column=1, sticky="w", padx=(0, 6))
            self._add_raw_entry(lr_grp, "Runner", "ExeName").grid(row=1, column=2, sticky="ew", pady=2)

            # 5. Dashboard
            dash_grp = ttk.LabelFrame(inner, text="Dashboard (<Dashboard>)", padding=10)
            dash_grp.pack(fill="x", pady=(0, 8))
            dash_grp.columnconfigure(1, weight=1)
            dash_grp.columnconfigure(3, weight=1)

            dash_chk = ttk.Frame(dash_grp)
            dash_chk.grid(row=0, column=0, columnspan=4, sticky="w", pady=(0, 6))
            self._add_check(dash_chk, "Dashboard", "Run", "Dashboard Run").pack(side="left", padx=(0, 14))
            self._add_check(dash_chk, "Dashboard", "IsNative", "IsNative").pack(side="left")

            self._add_entry_grid(dash_grp, 1, 0, "Dashboard", "ExeName", "ExeName:")
            self._add_entry_grid(dash_grp, 1, 2, "Dashboard", "Path", "Path:")
            self._add_entry_grid(dash_grp, 2, 0, "Dashboard", "MainProcessName", "MainProcessName:")
            self._add_entry_grid(dash_grp, 2, 2, "Dashboard", "MemoryShareName", "MemoryShareName:")
            self._add_entry_grid(dash_grp, 3, 0, "Dashboard", "LauncherProxyConnectServerID", "ProxyServerID:")

        def _build_xml_tab(self) -> None:
            info = ttk.Label(
                self.xml_tab,
                text="Edicao direta do XML decodificado (compativel com caracteres literais do Pugixml; salve diretamente como .bmd):",
                padding=(10, 6),
            )
            info.pack(fill="x")

            frame = ttk.Frame(self.xml_tab, padding=(10, 0, 10, 10))
            frame.pack(fill="both", expand=True)

            self.xml_text_widget = tk.Text(
                frame,
                wrap="none",
                font=("Consolas", 10),
                undo=True,
            )
            yscroll = ttk.Scrollbar(frame, orient="vertical", command=self.xml_text_widget.yview)
            xscroll = ttk.Scrollbar(frame, orient="horizontal", command=self.xml_text_widget.xview)
            self.xml_text_widget.configure(yscrollcommand=yscroll.set, xscrollcommand=xscroll.set)

            self.xml_text_widget.grid(row=0, column=0, sticky="nsew")
            yscroll.grid(row=0, column=1, sticky="ns")
            xscroll.grid(row=1, column=0, sticky="ew")
            frame.rowconfigure(0, weight=1)
            frame.columnconfigure(0, weight=1)

        def _add_raw_entry(self, parent: tk.Widget, tag: str, attr: str, secret: bool = False) -> ttk.Entry:
            var = tk.StringVar()
            self.field_vars[(tag, attr)] = var
            entry = ttk.Entry(parent, textvariable=var, show="*" if secret else "")
            if secret:
                self.secret_entries.append(entry)
            return entry

        def _add_entry(self, parent: tk.Widget, row: int, tag: str, attr: str, label: str, secret: bool = False) -> tk.StringVar:
            ttk.Label(parent, text=label).grid(row=row, column=0, sticky="w", padx=(0, 8), pady=3)
            entry = self._add_raw_entry(parent, tag, attr, secret=secret)
            entry.grid(row=row, column=1, columnspan=2, sticky="ew", pady=3)
            return self.field_vars[(tag, attr)]  # type: ignore[return-value]

        def _add_entry_grid(self, parent: tk.Widget, row: int, col: int, tag: str, attr: str, label: str, secret: bool = False) -> None:
            ttk.Label(parent, text=label).grid(row=row, column=col, sticky="w", padx=(0 if col == 0 else 12, 6), pady=3)
            entry = self._add_raw_entry(parent, tag, attr, secret=secret)
            entry.grid(row=row, column=col + 1, sticky="ew", pady=3)

        def _add_check(self, parent: tk.Widget, tag: str, attr: str, label: str) -> ttk.Checkbutton:
            var = tk.StringVar(value="0")
            self.field_vars[(tag, attr)] = var
            return ttk.Checkbutton(parent, text=label, variable=var, onvalue="1", offvalue="0")

        def _toggle_secrets(self) -> None:
            show_char = "" if self.show_secrets_var.get() else "*"
            for entry in self.secret_entries:
                entry.configure(show=show_char)

        def _update_title_preview(self) -> None:
            var = self.field_vars.get(("Main", "GameWindowName"))
            name = var.get() if var else ""
            self.title_preview_var.set(f'Previa: "{name} - Powered by IGCN"')
            self.title_len_var.set(f"{len(name)}/63 chars")

        def _bind_shortcuts(self) -> None:
            self.root.bind("<Control-s>", lambda _e: self.on_save_bmd())
            self.root.bind("<Control-o>", lambda _e: self.on_open_bmd())

        def _populate_form_from_xml(self, xml_text: str) -> None:
            self.syncing = True
            try:
                tags = parse_xml_tags(xml_text)
                for (tag, attr), var in self.field_vars.items():
                    val = tags.get(tag, {}).get(attr, "")
                    if isinstance(var, tk.StringVar):
                        var.set(val)
                self._update_title_preview()
            finally:
                self.syncing = False

        def _apply_form_to_xml(self, xml_text: str) -> str:
            if "<ServerInfo" not in xml_text:
                return xml_text
            updated = xml_text
            existing = parse_xml_tags(xml_text)
            for (tag, attr), var in self.field_vars.items():
                if tag not in existing:
                    continue
                val = str(var.get())
                if existing[tag].get(attr) != val:
                    updated = update_xml_attribute(updated, tag, attr, val)
            return updated

        def _set_xml_widget_text(self, xml_text: str) -> None:
            self.xml_text_widget.delete("1.0", "end")
            self.xml_text_widget.insert("1.0", xml_text)

        def _get_xml_widget_text(self) -> str:
            # Tk Text adiciona '\n' ao final; remove somente o '\n' sintetico final
            txt = self.xml_text_widget.get("1.0", "end-1c")
            if "\r\n" in self.raw_xml_text and "\r\n" not in txt:
                txt = txt.replace("\n", "\r\n")
            return txt

        def on_tab_changed(self, _event: tk.Event) -> None:
            current_tab = self.notebook.index(self.notebook.select())
            if current_tab == self.last_tab_index:
                return
            try:
                if self.last_tab_index == 0 and current_tab == 1:
                    self.raw_xml_text = self._apply_form_to_xml(self.raw_xml_text)
                    self._set_xml_widget_text(self.raw_xml_text)
                elif self.last_tab_index == 1 and current_tab == 0:
                    self.raw_xml_text = self._get_xml_widget_text()
                    self._populate_form_from_xml(self.raw_xml_text)
            except Exception as exc:
                messagebox.showerror("Erro ao sincronizar XML", str(exc))
            self.last_tab_index = current_tab

        def _collect_current_xml(self) -> str:
            tab_idx = self.notebook.index(self.notebook.select())
            if tab_idx == 1:
                self.raw_xml_text = self._get_xml_widget_text()
            else:
                self.raw_xml_text = self._apply_form_to_xml(self.raw_xml_text)
                self._set_xml_widget_text(self.raw_xml_text)
            return self.raw_xml_text

        def load_bmd(self, path: Path) -> None:
            try:
                xml_text = read_bmd_text(path)
            except Exception as exc:
                messagebox.showerror("Erro ao abrir .bmd", f"Falha ao decodificar {path}:\n{exc}")
                return

            self.current_path = path
            self.raw_xml_text = xml_text
            self.path_label_var.set(str(path))
            self._set_xml_widget_text(xml_text)
            self._populate_form_from_xml(xml_text)

            if "<ServerInfo" not in xml_text:
                self.notebook.select(1)
            else:
                self.notebook.select(0)

            self.status_var.set(f"Carregado: {path.name} ({path.stat().st_size} bytes)")

        def on_open_bmd(self) -> None:
            initial_dir = str(self.current_path.parent) if self.current_path else str(Path.cwd())
            selected = filedialog.askopenfilename(
                title="Abrir arquivo .bmd",
                initialdir=initial_dir,
                filetypes=[("Arquivos BMD", "*.bmd"), ("Todos os arquivos", "*.*")],
            )
            if selected:
                self.load_bmd(Path(selected))

        def on_reload(self) -> None:
            if self.current_path and self.current_path.is_file():
                self.load_bmd(self.current_path)

        def on_save_bmd(self) -> None:
            try:
                xml_text = self._collect_current_xml()
                warnings = validate_xml_text(xml_text, require_serverinfo="<ServerInfo" in xml_text)
            except Exception as exc:
                messagebox.showerror("Validacao falhou", str(exc))
                return

            if warnings:
                proceed = messagebox.askyesno(
                    "Avisos de validacao",
                    "\n".join(warnings) + "\n\nDeseja salvar mesmo assim?",
                )
                if not proceed:
                    return

            target = self.current_path
            if target is None:
                selected = filedialog.asksaveasfilename(
                    title="Salvar arquivo .bmd",
                    defaultextension=".bmd",
                    filetypes=[("Arquivos BMD", "*.bmd"), ("Todos os arquivos", "*.*")],
                )
                if not selected:
                    return
                target = Path(selected)

            try:
                write_bmd_text(target, xml_text, create_backup=self.backup_var.get())
            except Exception as exc:
                messagebox.showerror("Erro ao salvar .bmd", str(exc))
                return

            self.current_path = target
            self.path_label_var.set(str(target))
            bak_info = " (backup .bak atualizado)" if self.backup_var.get() else ""
            self.status_var.set(f"Salvo: {target.name} ({target.stat().st_size} bytes){bak_info}")

        def on_export_xml(self) -> None:
            try:
                xml_text = self._collect_current_xml()
            except Exception as exc:
                messagebox.showerror("Erro ao preparar XML", str(exc))
                return

            default_name = (self.current_path.stem + ".xml") if self.current_path else "ServerInfo.xml"
            initial_dir = str(self.current_path.parent) if self.current_path else str(Path.cwd())
            selected = filedialog.asksaveasfilename(
                title="Exportar XML decodificado",
                initialdir=initial_dir,
                initialfile=default_name,
                defaultextension=".xml",
                filetypes=[("Arquivos XML", "*.xml"), ("Todos os arquivos", "*.*")],
            )
            if not selected:
                return
            out = Path(selected)
            out.write_bytes(xml_text.encode("utf-8"))
            self.status_var.set(f"XML exportado: {out.name} ({out.stat().st_size} bytes)")

        def on_import_xml(self) -> None:
            initial_dir = str(self.current_path.parent) if self.current_path else str(Path.cwd())
            selected = filedialog.askopenfilename(
                title="Importar XML",
                initialdir=initial_dir,
                filetypes=[("Arquivos XML", "*.xml"), ("Todos os arquivos", "*.*")],
            )
            if not selected:
                return
            try:
                xml_text = Path(selected).read_bytes().decode("utf-8")
                validate_xml_text(xml_text, require_serverinfo=False)
            except Exception as exc:
                messagebox.showerror("Erro ao importar XML", str(exc))
                return

            self.raw_xml_text = xml_text
            self._set_xml_widget_text(xml_text)
            self._populate_form_from_xml(xml_text)
            self.notebook.select(0 if "<ServerInfo" in xml_text else 1)
            self.status_var.set(f"XML importado de {Path(selected).name} (clique em Salvar .bmd para gravar)")

    root = tk.Tk()
    ServerInfoEditorApp(root, initial_path)
    root.mainloop()


def build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Editor GUI e CLI para decodificar/editar/codificar ServerInfo.bmd (MU Online S22)."
    )
    parser.add_argument("bmd_file", nargs="?", help="Caminho opcional do .bmd (abre GUI se sem acoes CLI)")
    parser.add_argument("--decode", metavar="BMD", help="Decodifica um .bmd para XML (-o para arquivo ou stdout)")
    parser.add_argument("--encode", metavar="XML", help="Codifica um .xml para .bmd (-o para destino)")
    parser.add_argument("-o", "--output", metavar="DEST", help="Arquivo de saida para --decode ou --encode")
    parser.add_argument("--show", metavar="BMD", help="Exibe os atributos decodificados de um .bmd")
    parser.add_argument("--show-secrets", action="store_true", help="Exibe senhas em texto claro no --show")
    parser.add_argument(
        "--set",
        dest="set_pairs",
        nargs="+",
        metavar="TAG.ATTR=VALOR",
        help='Edita diretamente um ou mais atributos no .bmd (ex: Main.GameWindowName="MeuMU")',
    )
    parser.add_argument("--no-backup", action="store_true", help="Nao cria arquivo .bak antes de sobrescrever .bmd")
    return parser


def main() -> int:
    parser = build_arg_parser()
    args = parser.parse_args()

    cli_exit = run_cli(args)
    if cli_exit != -1:
        return cli_exit

    start_file = Path(args.bmd_file) if args.bmd_file else None
    launch_gui(start_file)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
