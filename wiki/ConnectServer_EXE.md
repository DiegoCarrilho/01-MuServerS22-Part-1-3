# ConnectServer_EXE (`IGC.ConnectServer.exe`)

Catálogo de endereços, timers e protocolo do **ConnectServer** (`zSources/ConnectServer/`).

---

## Metadados do Binário

- **Projeto C++:** `zSources/ConnectServer/ConnectServer.vcxproj` (`zSources/ConnectServer.sln`)
- **Versão / Build:** `21.2.3.4 S` (`CONNECTSERVER_VERSION`)
- **Arquitetura / ABI:** `x64` (padrão Release na solution) e `Win32`, `/MTd` (Debug) / `/MT` (Release)
- **Portas padrão (`MuServer/2. ConnectServer/Config.ini`):** TCP `44405` (`ConnectServerPort`), UDP `55667` (`GameServerPort`)

---

## Funções e Globais Localizados

Endereços S22 já referenciados em `zSources/ConnectServer/stdafx.h`, `ConnectServer.cpp` e `protocol.h`:

| Endereço (VA) | Símbolo / Finalidade | Arquivo C++ | Origem / Status | Observações |
| :--- | :--- | :--- | :--- | :--- |
| `0x14008D0D0` | `_tWinMain` | `ConnectServer.cpp` | `Confirmado (Código C++)` | Trecho após timers `0x101..0x103` virtualizado (`0x14008D311`, `0x14008D36C`) |
| `0x14008D1F1` | Formatação da string de versão `"21.2.3.4"` + `"S"` | `stdafx.h` | `Confirmado (Código C++)` | Origem de `CONNECTSERVER_VERSION` |
| `0x140332C38` | `g_hStatusBar` | `ConnectServer.cpp` | `Confirmado (Código C++)` | Handle da barra de status |
| `0x1400822F0` | `CAuthClient::Start` | `ConnectServer.cpp` | `Virtualizado/Emulado` | Timers `0x105` (1000 ms) e `0x106` (100 ms) |
| `0x14008BB00` | Início do listen socket (`IOCP`) | `ConnectServer.cpp` | `Virtualizado/Emulado` | No código reconstruído inicia após título da janela |
| `0x1400911B0` | `CUserMng` (timer `0x104` / `WM_USER_CHECK`) | `ConnectServer.cpp` | `Virtualizado/Emulado` | Intervalo de 1000 ms |
| `0x14008E6A0` | `SCSendAutoUpdateData` | `protocol.h` | `Confirmado (Código C++)` | Trata `CS_HEAD_VERSION_CHECK` (`0x05`) |

---

## Estruturas de Protocolo Confirmadas (`protocol.h`)

- `PMSG_CLIENTVERSION` (`sizeof == 6`): `ClientMainVersion` (`+3`), `ClientHeadVersion` (`+4`), `ClientSubVersion` (`+5`).
- `PMSG_VERSIONOK` (`sizeof == 4`): `VersionOK` (`+3`).
