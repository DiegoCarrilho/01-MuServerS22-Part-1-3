# Main_EXE (`MuClient/main.exe`)

Catálogo de endereços, estruturas, offsets e pontos de hook do executável principal do cliente **MU Online Season 22 Part 1-1**.

---

## Metadados do Binário

- **Arquivo empacotado (produção):** `MuClient/main.exe` (~35,19 MB)
- **Arquivo desempacotado (alvo REA):** `MuClient/unpacked_main.exe` (~96,22 MB) — **use este arquivo no REA** para confirmar endereços, prólogos, structs, vtables, hooks e patches aplicados pela `IGC.dll` (`zSources/ClientDLL/`)
- **Versão / Build:** Season 22 Part 1-1 (cliente compatível com `IGC.dll` `22.1.1.0 T4`)
- **Arquitetura / ABI:** `Win32` (x86), ABI Release `/MD` (passa `std::string` em layout Release para hooks da `IGC.dll`)
- **Proteção:** O `main.exe` inicia empacotado/protegido e realiza unpack em memória antes da inicialização completa (`WinMain`). `unpacked_main.exe` é o dump desempacotado para análise estática no REA.

---

## Pontos de Sincronização e Globais Confirmados

| Endereço (VA) | Símbolo / Finalidade | Tipo / Valor | Origem / Status | Observações |
| :--- | :--- | :--- | :--- | :--- |
| `0x0205DFEC` | `MAIN_INIT_CHECK` | `BYTE` (`0x32` = `'2'`) | `Confirmado (Código C++)` | Primeiro byte de versão do `main.exe` (`'1' + 1`); `IGC.dll` faz polling em `InitThread` até virar `0x32` após o unpack do protetor |

---

## Funções, Offsets e Hooks a Catalogar

> **Instrução:** sempre que localizar novos endereços do `main.exe` ao atualizar `zSources/ClientDLL/` via `IGC_dump.dll` (hooks do `MainPatch`, `ProtocolParse`, `GameProtocol`, `Engine`, `NewUIManager`, `CustomMap`, `CustomMonster`, etc.), registre-os nesta página usando o formato de [TEMPLATE.md](TEMPLATE.md).
