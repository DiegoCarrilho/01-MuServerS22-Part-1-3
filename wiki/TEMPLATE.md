# <Nome do Binário ou Módulo>

Modelo padrão para documentar descobertas de executáveis (`.exe`) e bibliotecas (`.dll`).

---

## Metadados do Binário

- **Arquivo analisado:** `<caminho relativo do .exe ou .dll>`
- **Versão / Build:** `<versão>`
- **Arquitetura / ABI:** `<Win32 (x86) | x64>` / `<Runtime Library>`
- **Image Base:** `<0x...>`
- **Projeto C++ correspondente:** `<zSources/...>`
- **SHA-256 / Evidence ID (REA):** `<opcional: hash e/ou parent_evidence_id>`

---

## Funções e Símbolos Localizados

| Endereço (VA) | RVA | Nome / Assinatura | Arquivo C++ | Origem / Status | Observações |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0x00000000` | `0x00000` | `ExemploFuncao(...)` | `zSources/.../Arquivo.cpp` | `Observado (REA/Dump)` | Detalhes de chamada / convenção |

---

## Globais, Ponteiros e Constantes

| Endereço (VA) | RVA | Símbolo / Finalidade | Tipo / Tamanho | Origem / Status | Observações |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0x00000000` | `0x00000` | `g_Exemplo` | `DWORD` / `class ...` | `Confirmado (Código C++)` | Uso e inicialização |

---

## Estruturas e Offsets

### `<NomeDaStruct>` (`sizeof = 0x...`)

| Offset | Campo | Tipo | Origem / Status | Observações |
| :--- | :--- | :--- | :--- | :--- |
| `+0x00` | `m_Campo` | `int` | `Observado (REA/Dump)` | Descrição |

---

## Hooks e Patches

| Endereço Alvo | Tipo | Handler / Destino (`zSources/`) | Origem / Status | Observações / Dependências |
| :--- | :--- | :--- | :--- | :--- |
| `0x00000000` | `MinHook` / `Patch byte` | `Hook_Exemplo` (`Arquivo.cpp`) | `Confirmado (Código C++)` | Ordem de setup / pré-condições |

---

## Notas de Comportamento e Pendências

- **Observações estáticas:** `<o que foi visto diretamente no binário>`
- **Inferências / Lacunas:** `<o que ainda falta confirmar ou testar>`
