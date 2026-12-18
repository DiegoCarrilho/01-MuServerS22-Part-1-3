# IGC_DLL (`IGC.dll` ↔ `zSources/dump/IGC_dump.dll`)

Catálogo de endereços, objetos globais e inicialização da DLL do cliente **Season 22 Part 1-1**.

---

## Metadados do Binário

- **Binário de referência (DLL):** `zSources/dump/IGC_dump.dll` (~30 MB)
- **Binário de confirmação (Main):** `MuClient/unpacked_main.exe` (~96,22 MB) — todos os hooks, patches e endereços do cliente referenciados pela `IGC.dll` devem ser confirmados via REA neste executável e registrados de forma cruzada em [Main_EXE.md](Main_EXE.md)
- **Versão / Build:** `22.1.1.0 T4`
- **Arquitetura / ABI:** `Win32` (x86), `/MD` (`MultiThreadedDLL`), `NDEBUG` (obrigatório para compatibilidade de `std::string` com `main.exe`)
- **Image Base (dump):** `0x10D10000`
- **Projeto C++ correspondente:** `zSources/IGC_DLL.sln` (`zSources/ClientDLL/IGC_DLL.vcxproj`)

---

## Pontos de Entrada e Fluxo de Inicialização

Fonte confirmada em `zSources/ClientDLL/dllmain.cpp`:

| Endereço (VA) | RVA | Símbolo / Função | Arquivo C++ | Origem / Status | Observações |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0x10D71D80` | `0x61D80` | `DllMain` | `dllmain.cpp` | `Confirmado (Código C++)` | Chamada por `dllmain_dispatch` (`0x10E4294B`) após init da CRT; chama `Init()` no `DLL_PROCESS_ATTACH` |
| `0x10E4294B` | `0x13294B` | `dllmain_dispatch` | CRT / dump | `Confirmado (Código C++)` | Dispatcher CRT que invoca `DllMain` |
| `0x10D71B70` | `0x61B70` | `Init()` (export `?Init@@YAHXZ`) | `dllmain.cpp` | `Confirmado (Código C++)` | Carrega `g_Config`, `gLanguage`, checa fonte e cria `InitThread` se `MAIN_INIT_CHECK != 0x32` |
| `0x10D71D20` | `0x61D20` | `InitThread` | `dllmain.cpp` | `Confirmado (Código C++)` | Aguarda `0x0205DFEC == 0x32` (`MAIN_INIT_CHECK` no `main.exe` após unpack) e chama `Setup()` |
| `0x10D71BD0` | `0x61BD0` | `Setup()` | `dllmain.cpp` | `Confirmado (Código C++)` | Inicializa os 32 subsistemas da `IGC.dll` em ordem fixa |

### Chamadas de `Init()` (`0x10D71B70`)

| Endereço Função | Endereço Objeto | Chamada C++ | Origem / Status | Observações |
| :--- | :--- | :--- | :--- | :--- |
| `0x10D1C590` | `0x10EFB670` | `g_Config.Load()` | `Confirmado (Código C++)` | Lê `MuClient/config.ini` |
| `0x10D45A10` | `0x10F9B270` | `gLanguage.Init()` | `Confirmado (Código C++)` | Inicializa idioma |
| `0x10DB3CF0` | `0x10FE38F8` | `gFontLoader.CheckFont()` | `Confirmado (Código C++)` | Verifica `[InstallFont]` |

---

## Subsistemas Inicializados por `Setup()` (`0x10D71BD0`)

Ordem exata de chamada em `zSources/ClientDLL/dllmain.cpp`:

| # | Chamada C++ | Endereço Função (VA) | Endereço Objeto (VA) | Origem / Status | Observações |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | `gDllConsole.Init(DLLCONSOLE_TITLE)` | `0x10D2EE60` | `0x10F95F20` | `Confirmado (Código C++)` | Console de debug da DLL |
| 2 | `g_ServerInfo.Load(SERVERINFO_FILE)` | `0x10D7F610` | `0x10FDAF68` | `Confirmado (Código C++)` | Lê `ServerInfo` |
| 3 | `gLangExtension.Init()` | `0x10D77080` | `0x10FDA4B8` | `Virtualizado/Emulado` | Parte nativa em `0x10D77010` |
| 4 | `g_MainPatch.Init()` | `0x10D6D330` | `0x10EDFA50` | `Confirmado (Código C++)` | Patches binários no `main.exe` |
| 5 | `gWindowProc.Init()` | `0x10DBBD10` | `0x10FE4D58` | `Confirmado (Código C++)` | Hook de `WndProc` / input |
| 6 | `gFontRenderer.Init(...)` | `0x10DB6390` | `0x10FE3908` | `Confirmado (Código C++)` | `[InstallFont] Size` em `0x10EFB6BC` |
| 7 | `gProtocolParse.Init()` | `0x10D7D720` | `0x10FDAE98` | `Confirmado (Código C++)` | Hooks de parsing de pacotes S22 |
| 8 | `gAntiHack.Init()` | `0x10D165E0` | `0x10EEB3F0` | `Confirmado (Código C++)` | Proteções client-side |
| 9 | `gFontWatch.Init()` | `0x10D8A570` | `0x10FE1BE0` | `Confirmado (Código C++)` | Monitoramento de fonte |
| 10 | `gCameraNew.Init()` | `0x10D185D0` | `0x10EEB438` | `Virtualizado/Emulado` | Câmera 3D recuperada por emulação |
| 11 | `gCustomRank.Init()` | `0x10D2E3B0` | `0x10F93B08` | `Confirmado (Código C++)` | Custom Rank |
| 12 | `gRankBar.Clear()` | `0x10D71880` | `0x10FB1050` | `Confirmado (Código C++)` | Limpeza da barra de rank |
| 13 | `gCharacterInfo.Init()` | `0x10D1B090` | `0x10EEB5D0` | `Confirmado (Código C++)` | Informações estendidas de personagem |
| 14 | `gCharacterSelect.Init()` | `0x10D1BC30` | `0x10EFB658` | `Confirmado (Código C++)` | Tela de seleção de personagem |
| 15 | `gItemExt.Init()` | `0x10D74020` | `0x10FD9F88` | `Confirmado (Código C++)` | Extensões de itens |
| 16 | `gCustomJewels.Init()` | `0x10D258C0` | `0x10EFDED4` | `Confirmado (Código C++)` | Joias customizadas |
| 17 | `gItemStaticOption.Init()` | `0x10D3DDD0` | `0x10F9A720` | `Confirmado (Código C++)` | Opções estáticas de item |
| 18 | `gExtendedOption.Init()` | `0x10D31A90` | `0x10F98B70` | `Confirmado (Código C++)` | Opções estendidas |
| 19 | `gItemSellSystem.Init()` | `0x10D3A1F0` | `0x10F9A618` | `Confirmado (Código C++)` | Sistema de venda de itens |
| 20 | `gFlagSystem.Init()` | `0x10D345B0` | `0x10F98C08` | `Confirmado (Código C++)` | Sistema de bandeiras |
| 21 | `gMapAttrExt.Init()` | `0x10D6D690` | `0x10FB0F78` | `Confirmado (Código C++)` | Atributos estendidos de mapa |
| 22 | `gEventManagerEx.Init()` | `0x10D721F0` | `0x10FB16CC` | `Confirmado (Código C++)` | Event Manager estendido |
| 23 | `gServerListDisplay.Init()` | `0x10D80990` | `0x10FDB46C` | `Confirmado (Código C++)` | Exibição da lista de servidores |
| 24 | `gGensExt.Init()` | `0x10D72380` | `0x10FB16F0` | `Confirmado (Código C++)` | Extensões de Gens |
| 25 | `gReconnectSystem.Init()` | `0x10D7E260` | `0x10FDAEDC` | `Confirmado (Código C++)` | Sistema de reconexão |
| 26 | `gIGCDashboard.Init()` | `0x10D366D0` | `0x10F98E74` | `Confirmado (Código C++)` | Integração Dashboard / Discord |
| 27 | `gItemBankMng.Init()` | `0x10D37770` | `0x10F9A608` | `Virtualizado/Emulado` | Loader reconstruído |
| 28 | `gDailyReward.Init()` | `0x10D2E9D0` | `0x10F95DD8` | `Virtualizado/Emulado` | Loader reconstruído |
| 29 | `gSpecialShop.Init()` | `0x10D34AC0` | `0x10F98C38` | `Confirmado (Código C++)` | Special Shop |
| 30 | `gCustomMap.Init()` | `0x10D28340` | — | `Confirmado (Código C++)` | Mapas customizados (recursos mantêm owners do `main`) |
| 31 | `gCustomMonster.Init()` | `0x10D2B430` | `0x10EC6068` | `Confirmado (Código C++)` | Level hook, `CustomMonster.xdc` e hooks custom-monster/Game |
| 32 | `gModelView.Init()` | `0x10D68A40` | `0x10FA34C0` | `Confirmado (Código C++)` | Visualização de modelos 3D |

---

## Subpáginas e Próximos Módulos a Catalogar via REA

À medida que novas investigações em `IGC_dump.dll` forem realizadas com o REA, registre aqui os links e tabelas detalhadas por subsistema (ex.: `MainPatch`, `ProtocolParse`, `GameProtocol`, `Engine`, `LuaManager`, `LuaUIManager`, `CustomMap`, `CustomMonster`).
