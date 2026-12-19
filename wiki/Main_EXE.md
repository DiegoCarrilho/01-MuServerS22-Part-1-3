# Main_EXE (`MuClient/main.exe`)

Catálogo de endereços, estruturas, offsets e pontos de hook do executável principal do cliente **MU Online Season 22 Part 1-3** (endereços confirmados abaixo referem-se ao dump `unpacked_main.exe` da base Part 1-1).

---

## Metadados do Binário

- **Arquivo empacotado (produção — S22 Part 1-3):** `MuClient/main.exe` (`1.21.25.0`, 36.819.296 bytes / ~35,11 MB)
- **Arquivo desempacotado (alvo REA atual — base Part 1-1):** `MuClient/unpacked_main.exe` (100.895.232 bytes / ~96,22 MB) — os endereços e hooks confirmados abaixo vêm deste dump (`22.1.1.0`); pendente unpack e revalidação via REA para o `main.exe` `1.21.25.0`
- **Versão / Build:** S22 Part 1-3 (`MuClient/main.exe` `1.21.25.0`) / dump REA base Part 1-1 (`2245:` em `0x0205DFF8`, serial `IB7754Ie0fWROsA9` em `0x0205E000`)
- **Arquitetura / ABI:** `Win32` (x86), `ImageBase = 0x00400000`, `EntryPointVA = 0x016FA6C0`, ABI Release `/MD` (passa `std::string` em layout Release para hooks da `IGC.dll`). No dump desempacotado, a `IGC.dll` live estava carregada em `0x10F10000` (delta `+0x220000` sobre `zSources/dump/IGC_dump.dll`).
- **Proteção:** O `main.exe` inicia empacotado/protegido e realiza unpack em memória antes da inicialização completa (`WinMain`). `unpacked_main.exe` é o dump desempacotado para análise estática no REA.

---

## Pontos de Sincronização e Globais Confirmados

| Endereço (VA) | Símbolo / Finalidade | Tipo / Valor | Origem / Status | Observações |
| :--- | :--- | :--- | :--- | :--- |
| `0x0205DFEC` | `MAIN_INIT_CHECK` | `BYTE` (`0x01` no arquivo, `0x32` após unpack) | `Observado (REA/Dump)` | Primeiro byte de versão do `main.exe`; `IGC.dll` faz polling em `InitThread` até virar `0x32` |

---

## Hooks Confirmados em `unpacked_main.exe`

### `ChatExt` (`zSources/ClientDLL/ChatExt.cpp` / `.h`) — Lote 1

| Endereço Alvo | Tipo | Bytes Originais / Patch | Handler (`IGC_dump.dll`) | Retorno | Observações |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0x009C6AAB` | Patch byte | `0x78` (120) *(substitui `0x3C` de `MainPatch.cpp`)* | — | — | Limite de tamanho de chat/whisper |
| `0x009C5920` | Patch byte | `0x78` (120) | — | — | Limite de buffer de chat |
| `0x009C592F` | Patch byte | `0x78` (120) | — | — | Limite de buffer de chat |
| `0x009C6DC7` | Patch byte | `0x79` (121) | — | — | Comparação `cmp eax, 0x79` / `push 0x79` |
| `0x009C6DCB` | Patch byte | `0x79` (121) | — | — | Limite `push 0x79` |
| `0x00835021` | `JMP` hook | `E9 ...` | `ChatSendHook1` (`0x10D4ED60`) | `0x00835073` | Envio estendido (`ebp - 0xA4`) |
| `0x009C5C71` | `JMP` hook | `E9 ...` | `ChatRecvLenHook` (`0x10D4ED30`) | `0x009C5C7F` | Cálculo seguro de comprimento (`GetChatTextLength`) |
| `0x009C6046` | `JMP` hook | `E9 ...` | `ChatRecvCopyHook` (`0x10D4ED80`) | `0x009C6050` | Cópia de mensagem recebida (`CopyChatText`) |
| `0x009C7BE3` | `JMP` hook | `E9 ...` | `ChatSendHook2` (`0x10D4EDA0`) | `0x009C7C26` | Segundo caminho de envio estendido (`ebp - 0x74`) |

### `PlayerSkin` (`zSources/ClientDLL/PlayerSkin.cpp` / `.h`) — Lote 2

Todos os 4 hooks confirmados byte a byte em `MuClient/unpacked_main.exe` (com `IGC.dll` carregada em `0x10F10000`, delta `+0x220000` sobre `IGC_dump.dll`):

| Endereço Alvo | Tipo | Destino (`IGC_dump.dll`) | Retorno / Original | Observações |
| :--- | :--- | :--- | :--- | :--- |
| `0x0113622E` | `JMP` hook | `ChangeCharacterExtHook` (`0x10D498C0`) | `0x01136233` | Intercepta `ChangeCharacterExt` após prólogo (`push ebp; mov ebp, esp; push -1`) |
| `0x01124C70` | `CALL` hook | `RenderEquipCallHook` (`0x10D4A640`) | `0x0115A4A6` | Substitui chamada de renderização de equipamento; salva `g_lpLastRenderedChar` |
| `0x01133518` | `JMP` hook | `PostMonsterRenderHook` (`0x10D498F0`) | `0x0113351D` | Pós-render de monstro (alvo também usado por `CustomMonster.cpp` `g_dwMonsterRenderDone`); lê flag em `[ebp-0x989]` e restaura `ecx = 0x020913A0` |
| `0x011520C3` | `JMP` hook | `CalcAttackSpeedHook` (`0x10D49690`) | `0x011520C9` | Cálculo de velocidade de ataque/animação (`sub esp, 0x1C` no trampolim) |

#### Funções e Offsets de Structs do Cliente (`unpacked_main.exe`) Usados pelo `PlayerSkin`

| Endereço / Offset | Papel no `main.exe` | Origem / Status | Observações |
| :--- | :--- | :--- | :--- |
| `0x0069BD81` | `GetCharacterClientManager()` (`__cdecl`) | `Observado (REA/Dump)` | Retorna instância do gerenciador de personagens |
| `0x006DF2A0` | `FindCharacterByKey(key)` (`__thiscall`) | `Observado (REA/Dump)` | Resolve `CHARACTER*` a partir de `iKey` |
| `0x006A37D2` | `GetModelManager()` (`__cdecl`) | `Observado (REA/Dump)` | Retorna gerenciador de `BMD` |
| `0x00C2E987` | `GetModel(modelId)` (`__thiscall`) | `Observado (REA/Dump)` | `0x0A94` (`2708`) = `MODEL_PLAYER`, `0x0AE9` (`2793`) = base `MODEL_ITEM` |
| `0x0115204F` | `DecodeItemLevel(bits)` (`__cdecl`) | `Observado (REA/Dump)` | Converte 3 bits de nível no CharSet |
| `0x01137373` | `DecodeWingCharSet(charSet, lpChar)` (`__cdecl`) | `Observado (REA/Dump)` | Decodifica wing/cape para `lpChar + 0x21AC` |
| `0x01077410` | `RenderPartObject(...)` (`__cdecl`, 12 args) | `Observado (REA/Dump)` | Renderiza arma/wing no bone vinculado |
| `0x020913A0` | Instância global (`ecx`) pós-render | `Observado (REA/Dump)` | Restaurada antes do retorno `0x0113351D` |
| `CHARACTER` offsets | `+0x0E` Live (`BYTE`), `+0x14E` MonsterType (`short`), `+0x19B4`/`+0x1DB0`/`+0x21AC` Parts (`0x3FC` stride, wing em `+0x21AC`, scale `+0x14`), `+0x3297` Kind (`1`), `+0x32B8` Obj.Type (`DWORD`) | `Observado (REA/Dump)` | Validados em `CalcAttackSpeedHook`, `IsPlayerSkin`, `DecodeEquipment` e `RenderEquipment` |
| `OBJECT` / `BMD` offsets | `OBJECT+0x5C` Model (`int`), `OBJECT+0x318` BoneTransform (`float*`); `BMD+0x22` NumBones (`short`), `+0x26` NumActions (`short`), `+0x2C` Bones (`Bone_t*`, stride `0x8C`), `+0x30` Actions (`+0x08` NumKeys `short`) | `Observado (REA/Dump)` | Validados em `ResolveModelLinks` e `RenderEquipment` |

### `CharacterInfo` (`btNotAddMasterLevelToLevel`) e Patches Locais — Lote 3

Todos os 4 alvos de `call 0x007423A1` (`GetLevel` de `CHARACTER_ATTRIBUTE*`) e o patch de nível `W` confirmados em `MuClient/unpacked_main.exe`:

| Endereço Alvo | Bytes Originais (`unpacked_main.exe`) | Destino / Patch | Observações |
| :--- | :--- | :--- | :--- |
| `0x0090A4E1` | `e8 bb 7e e3 ff` (`call 0x007423A1`) | `CCharacterInfo::GetShownLevel` (`0x10CFADB0`) | 1º ponto de `PatchNotAddMasterLevel` |
| `0x009844AC` | `e8 f0 de db ff` (`call 0x007423A1`) | `CCharacterInfo::GetShownLevel` (`0x10CFADB0`) | 2º ponto de `PatchNotAddMasterLevel` |
| `0x00995A53` | `e8 49 c9 da ff` (`call 0x007423A1`) | `CCharacterInfo::GetShownLevel` (`0x10CFADB0`) | 3º ponto de `PatchNotAddMasterLevel` |
| `0x00996877` | `e8 25 bb da ff` (`call 0x007423A1`) | `CCharacterInfo::GetShownLevel` (`0x10CFADB0`) | **4º ponto adicionado no Lote 3** (faltava em `CharacterInfo.cpp`) |
| `0x01024319` | `25 00 00 00 ff c1 e8 18` | `SetByte` `0x0102431C/1D/20` (`MainPatch.cpp`) | Correção local da máscara/shift do nível `W` (mantida) |
| `0x010484CB` | `75 20` (`jne 0x010484ED` em `CWsctlc::Connect` `0x01048427`) | `MemSet(0x010484CB, ASM_JMPS, 1)` (`EB 20`, `jmp short 0x010484ED`, `MainPatch.cpp`) | Correção local: `0x010484C4..0x010484E8` rejeita explicitamente `127.0.0.1` (`7F 00 00 01`) retornando `FALSE` antes de chamar `connect()` |

### Hooks Virtualizados (`CustomMap` `.xtt`/`.xap`/`.xbj`) — Fronteira Protegida

Confirmados em `MuClient/unpacked_main.exe` apontando para wrappers `.text` que saltam diretamente para `.winlice` na `IGC_dump.dll` (leitores nativos `.att`/`.map`/`.obj` do `main.exe` mantidos):

- `0x014A2EF1`: `JMP` → `0x10F274D0` (`IGC_dump.dll` `0x10D074D0`, string próxima `'%s file not found.'`, `.xtt`/`.att`)
- `0x014A2A6E`: `JMP` → `0x10F27930` (`IGC_dump.dll` `0x10D07930`, `.xap`/`.map`)
- `0x014B3795`: `JMP` → `0x10F27B40` (`IGC_dump.dll` `0x10D07B40`, string próxima `'%s file not found.'`, `.xbj`/`.obj`)

---

## Sistemas de Log Confirmados em `unpacked_main.exe`

| Sistema / Arquivo | Endereços (VA) / Xrefs | Detalhes |
| :--- | :--- | :--- |
| **`CErrorReport` (`MuError.log`)** | Objeto `g_ErrorReport` em `0x0733D340`; `Create` `0x00FACECA` (`MuError.log` `0x01D67EE8`, xref `0x00FACE1B`; `MuError%d.log` `0x01D67F30`, xref `0x00FACF7D`); `Write` `0x00FADB10` (`__cdecl`: `Write(&g_ErrorReport, fmt, ...)`) | Logger principal do `main.exe`. Ex.: chamada em `0x010483A5` registra `"[Socket Closed][Clear PacketQueue]"` (`0x01D69FD0`). |
| **Crash / Minidump** | `CrashLog.txt` `0x01D67C14` (xref `0x00FABD9D`); `CrashLog_%d.txt` `0x01D67C24`; `crash_%04d%02d%02d_%02d%02d%02d.dmp` `0x01D66EC8`; RTTI `.?AVCCallStackDump@leaf@@` | Grava minidump e call stack em crashes. O uploader SFTP Webzen associado já é ignorado por `UploaderSkip` (`0x00FAC452` em `MainPatch.cpp`). |
| **EventPipe (`.\EventPipe.Log`)** | String `0x01DCF438` (xref `0x0061A01A`), objeto global `0x0C13E83C`, init `0x006222A0` | Log auxiliar interno do cliente para eventos de pipe. |
| **RTTI e classes internas** | `.?AVCHtmlLog@leaf@@`, `.?AVCMuRGReport@@` / `.?AVIRGReportObj@ResourceGuard@@`, `.?AVLogBase@@` / `.?AVLogContextExitor@@` / `.?AVLogNull@@`, `ConsoleWindowClass` `0x01D68530` (xref `0x00FB0CAB`) | Classes auxiliares de log HTML, ResourceGuard e logging nulo/desabilitado em Release; `ConsoleWindowClass` é apenas verificação de janela. |
