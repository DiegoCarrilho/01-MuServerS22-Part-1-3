# MU Online — Season 22 Part 1-3 (IGC Server Suite)

Workspace completo de servidor, código-fonte C++ e cliente para **MU Online Season 22 Part 1-3** (`MuServer/` e `MuClient/` atualizados para Part 1-3: `IGC.dll` `22.13.0+13`, `main.exe` `1.21.25.0`, `Game Launcher.exe` `1.12.1.3`), baseado na arquitetura **IGC Server Suite**. O código-fonte C++ em `zSources/` e os dumps de referência REA atuais permanecem na base `22.1.1.0` (`GAMESERVER_UPDATE=2201`) em evolução para Part 1-3.

> **Observação:** Os executáveis compilados do servidor (`.exe`) ficam em `C:\MuServer\` (fora do Git). Compile via `Tools\Sync-MuServer.ps1 -Build` ou `MSBuild.exe` antes de iniciar o servidor.

---

## Estrutura do Projeto

```text
01-MuServerS22 Part 1-1/
├── zSources/                      # Código-fonte C++ (Visual Studio, Toolset v143, Windows SDK 10.0)
│   ├── IGC_Server_Suite_9.5.sln   # Solution agregadora (GameServer, DataServer, ConnectServer, ClientDLL)
│   ├── GameServer.sln             # Solution isolada do GameServer
│   ├── DataServer.sln             # Solution isolada do DataServer
│   ├── ConnectServer.sln          # Solution isolada do ConnectServer
│   ├── IGC_DLL.sln                # Solution isolada da ClientDLL (IGC.dll)
│   ├── GameServer/                # Núcleo do servidor de jogo (x64, ~316 .cpp / ~340 .h) + _port/
│   ├── DataServer/                # JoinServer + DataServer + ExDataServer (x64, ~48 .cpp / ~54 .h)
│   ├── ConnectServer/             # Gateway de conexão TCP/UDP e auto-update (x64/Win32, ~11 .cpp / ~15 .h)
│   ├── ClientDLL/                 # DLL injetada no main.exe do cliente (Win32 obrigatório, ~103 .cpp / ~198 .h) + FreeType/ + _port/
│   ├── Library/                   # Dependências vendored (Boost, Cryptopp, Glee, iniparser, lua, lua54, LuaJIT, MinHook, mpir, Pugixml, Vld)
│   └── dump/                      # Binário de referência Part 1-1 (IGC_dump.dll, base 0x10CF0000) usado com REA
│
├── Database/                      # Scripts SQL idempotentes (00..08_*.sql) + Install-Databases.ps1
│
├── Tools/                         # Utilitários locais (Sync-MuServer.ps1, ServerInfoEditorCpp/)
│
├── MuServer/                      # Configurações, XMLs, INIs, bancos de itens/monstros e scripts S22 Part 1-3 (saída runtime: C:\MuServer\)
│   ├── 1. DataServer/             # Configuração do DataServer principal (Regular)
│   ├── 1. DataServer_BattleCore/  # Configuração do DataServer dedicado ao BattleCore
│   ├── 2. ConnectServer/          # Config.ini, ServerList.xml e News.dat
│   ├── 3. GameServer_Regular/     # GameServer comum (ServerType=0, ServerCode=0)
│   ├── 4. GameServer_Arca/        # Arca Battle (ServerType=2, ServerCode=13)
│   ├── 5. GameServer_Siege/       # Castle Siege & Crywolf (ServerType=1, ServerCode=14)
│   ├── 6. GameServer_Market/      # Loren Market, Event Square, BC/CC/DS/IT Renewal (ServerType=3, ServerCode=12)
│   ├── 7. ChatServer/             # Configuração do ChatServer (somente runtime/config, sem código-fonte em zSources/)
│   ├── 8. GameServer_Instance/    # Labyrinth, Imperial Guardian, 4th/5th Class Quest (ServerType=5, ServerCode=15)
│   ├── 9. GameServer_BattleCore/  # BattleCore Server (ServerType=4, ServerCode=480)
│   ├── GameServer_Types.txt       # Resumo oficial dos 6 tipos de GameServer
│   └── Data/                      # Dados globais (Common.ini, MapServerInfo.xml, Items/, Monsters/, Quests/, Scripts/, Plugins/, etc.)
│
└── MuClient/                      # Cliente MU Online Season 22 Part 1-3 pré-montado
    ├── main.exe                   # Executável principal do cliente S22 Part 1-3 (1.21.25.0, empacotado)
    ├── unpacked_main.exe          # Dump desempacotado base Part 1-1 (~96,22 MB) usado em dev com REA (pendente re-dump para 1.21.25.0; não distribuir)
    ├── Game Launcher.exe          # Launcher do cliente S22 Part 1-3 (1.12.1.3)
    ├── IGC.dll                    # DLL do cliente S22 Part 1-3 (22.13.0+13) — compilação local em zSources/ gera base 22.1.1.0 T4
    ├── config.ini                 # Configurações de performance, gráficos, idioma, fonte e debug Lua
    ├── freetype.dll / DSETUP.dll / awesomium_process.exe / muplayer.exe / Popup.exe
    ├── Data/World148/ & Object148/# Assets do mapa Arcana Archive (S22 Part 1-3)
    └── Data/Custom/Scripts/       # Scripts LuaJIT do cliente (UI/*.usc, Game/*.gsc, ExpToolTip.lsc; .lua em dev)

└── wiki/                          # Catálogo de engenharia reversa (.exe e .dll) para consulta rápida
    ├── INDEX.md                   # Índice geral dos binários e status de mapeamento
    ├── TEMPLATE.md                # Modelo padrão para novas páginas e descobertas
    ├── IGC_DLL.md                 # Endereços e subsistemas da IGC.dll / IGC_dump.dll
    ├── Main_EXE.md                # Endereços, offsets e hooks do main.exe
    ├── GameServer_EXE.md          # Endereços e handlers do IGC.GameServer(_R).exe
    ├── DataServer_EXE.md          # Endereços e protocolos do IGC.DataServer.exe
    └── ConnectServer_EXE.md       # Endereços e timers do IGC.ConnectServer.exe
```

> **Nota sobre artefatos de referência e runtime:** `zSources/dump/IGC_dump.dll` (base `0x10D10000`) e `MuClient/unpacked_main.exe` (~96,22 MB) são utilizados ativamente com o **REA** (`reverse-engineer-anything`) como referências de engenharia reversa para atualizar e confirmar hooks, endereços e structs de `zSources/IGC_DLL.sln` (`zSources/ClientDLL/`). Já `zSources/GameServer/_port/` e `zSources/ClientDLL/_port/` guardam utilitários/callgraphs auxiliares de porting. Nenhum desses artefatos deve ser distribuído no cliente final de produção (`MuClient/`). `MuServer/7. ChatServer/` contém apenas configurações e dados de idioma (não há projeto C++ para o ChatServer em `zSources/`).

---

## Componentes e Topologia de Rede

### Projetos Compiláveis (`zSources/`)

| Projeto | Arquivo `.vcxproj` | Plataforma | Versão Interna | Binário Gerado | Papel |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **IGC.GameServer** | `zSources/GameServer/GameServer.vcxproj` | `x64` | `22.1.1.0` (`GAMESERVER_UPDATE=2201`) | `IGC.GameServer.exe` (Debug) / `IGC.GameServer_R.exe` (Release) | Lógica de jogo, combate, eventos, mapas, pacotes S22 e scripts Lua 5.4.8 |
| **IGC.DataServer** | `zSources/DataServer/DataServer.vcxproj` | `x64` | `22.1.1.0` | `IGC.DataServer.exe` | Unifica JoinServer, DataServer e ExDataServer via ODBC (SQL Server) |
| **IGC.ConnectServer** | `zSources/ConnectServer/ConnectServer.vcxproj` | `x64` / `Win32` | `21.2.3.4 S` | `IGC.ConnectServer.exe` | Lista de servidores, balanceamento/status via UDP e protocolo de auto-update |
| **IGC DLL** | `zSources/ClientDLL/IGC_DLL.vcxproj` | `Win32` (x86) | `22.1.1.0 T4` (src) / `22.13.0+13` (`MuClient/IGC.dll` Part 1-3) | `IGC.dll` | Patches no `main.exe`, protocolo S22, OpenGL/FreeType, UI customizada e LuaJIT |

### Instâncias do Servidor e Portas (`MuServer/`)

| Pasta | Módulo / Tipo | `ServerType` | `ServerCode` | Porta(s) | Exposição | Observações |
| :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| `1. DataServer` | Join / Data / ExDB (Regular) | — | — | Join `56970` / Data `56960` / ExDB `56906` | **Interna** (fechada) | DBs: `MuOnline`, `Events`, `Ranking` |
| `1. DataServer_BattleCore` | Join / Data / ExDB (BattleCore) | — | — | Join `56770` / Data `56760` / ExDB `56706` | **Interna** (fechada) | `IsBattleCoreServer = 1`; DBs: `BattleCore`, `Me_MuOnline` |
| `2. ConnectServer` | ConnectServer | — | — | TCP `44405` / UDP GS `55667` | TCP `44405` **Pública** / UDP **Interna** | Lê `ServerList.xml` e `Config.ini` |
| `7. ChatServer` | ChatServer (Friend/Messenger) | — | — | TCP `56980` (conecta ExDB `56906`) | TCP `56980` **Pública** | `config.ini` exige **UTF-8 sem BOM** |
| `3. GameServer_Regular` | GameServer Regular | `0` | `0` | TCP `56900` | **Pública** | Jogabilidade geral (`Visible="1"`) |
| `6. GameServer_Market` | GameServer Market | `3` | `12` | TCP `56912` | **Pública** | Loren Market, Event Square, BC, CC, DS, CC Survival, IT Renewal |
| `4. GameServer_Arca` | GameServer Arca | `2` | `13` | TCP `56913` | **Pública** | Arca Battle (`Visible="0"`, warp via `MapServerInfo.xml`) |
| `5. GameServer_Siege` | GameServer Siege | `1` | `14` | TCP `56914` | **Pública** | Castle Siege e Crywolf |
| `8. GameServer_Instance` | GameServer Instance | `5` | `15` | TCP `56915` | **Pública** | Labyrinth of Dimensions, Imperial Guardian, 4th/5th Class Quest |
| `9. GameServer_BattleCore` | GameServer BattleCore | `4` | `480` | TCP `56120` | **Pública** | Conecta ao `DataServer_BattleCore` (`56770`/`56760`, `ExDBPort=-1`) |

> **Ordem recomendada de inicialização:** `1. DataServer` (e `1. DataServer_BattleCore`, se usado) → `2. ConnectServer` → `7. ChatServer` → instâncias `GameServer_*`.

---

## Principais Recursos (Season 22 Part 1-3)

- **16 Classes Jogáveis:** Dark Wizard, Dark Knight, Fairy Elf, Magic Gladiator, Dark Lord, Summoner, Rage Fighter, Grow Lancer, Rune Wizard, Slayer, Gun Crusher, Light Wizard, Lemuria Mage, Illusion Knight, **Alchemist** e **Crusader**.
- **Novidades S22 Part 1-3 (`MuServer/` e `MuClient/`):** novo mapa **Arcana Archive** (`147_ArcanaArchive.att`, `World148`/`Object148`, `Sound/Arcana_Archive`), `LastManStandingV2.xml`, `IceWindValleyV2.xml`, `SpeedServerPlus.xml`, `SkinShop` (`SkinShop.lua`/`SkinShop.xml`/`SkinShop.sql`/`SkinShop.xdc`), `Emoji` (`Emoji.lua`/`Emoji.xml`), `VipShop.xml`, `NPC(492)_Moss.xml`, `Commands.xml`, `ConsoleText.xml`, `AllowedClientType.xml`, `DropCountLimit.xml`, `MasteryBonusOptions.xml` e `BeAttackHitLimit.xml`.
- **Progressão e Sistemas S22:** Nível Normal até `400`, Master Level até `1400`, 4th/5th Class Quest (`4thQuestArea.xml`, `5thQuestArea.xml`), 4th Skill Tree (`SkillTree4th.cpp`), Artifact (`ArtifactSystem.cpp`), Ability Card (`AbilityCard.cpp`), Pentagram & Mastery Pentagram, Wing Core & Wing Graded Options, Earring Attribute, Harmony Option Renewal, Socket Mix, Item Decomposition, MuHelper Plus e Hunting Record.
- **Eventos e Instâncias:** Castle Siege, Crywolf, Arca Battle, Blood Castle, Devil Square, Chaos Castle / Chaos Castle Final, Illusion Temple Renewal / League, Imperial Guardian, DoppelGanger, Labyrinth of Dimensions, Nixies Lake, God of Darkness, Season Pass, BaseBall, BombGame, JewelBingo, BlessingBox, EvoMon, MuRummy e Boss Battle.
- **Plugins & UI Customizada (`MuServer/Data/Plugins/PluginSettings.ini`):** Painel de comandos (`F1`: Reset, Clear Inventory, OffTrade, OffLevelling, Event Timer, Add Stats, Ranking Panel, Item Bank, Daily Rewards), Câmera 3D e sistema de janelas/mapas/monstros em Lua.

---

## Sistema Dual Lua (Servidor & Cliente)

O projeto utiliza **dois runtimes Lua distintos e independentes**:

1. **Servidor (`GameServer` — Lua 5.4.8)**
   - Compilado diretamente dentro do `GameServer` via `zSources/Library/lua54/lua54_lib.c` (com camada de compatibilidade `LuaCompat54.h`).
   - `MuServer/Data/Scripts/`: cálculos de personagem (`Character/CalcCharacter.lua`), fórmulas (`Misc/ExpCalc.lua`, `FruitCalc.lua`, `ItemCalc.lua`, `MiscCalc.lua`), scripts de bolsas/drops (`ItemBags/ItemBagScript.lua`) e habilidades por classe (`Skills/*.lua`).
   - `MuServer/Data/Plugins/LuaAPI/`: extensão **LuaAPI Core + LuaUI** (`Main.lua`, `Callbacks.lua`, `CallbacksDB.lua`, `CallbacksUI.lua`, `EventHandler.lua`, `Timers.lua`, janelas de exemplo como `Windows/CoinExchange.lua` e scripts SQL).

2. **Cliente (`ClientDLL` — LuaJIT / Lua 5.1)**
   - Linkado estaticamente via `lua51.lib` compilado pelo script `zSources/Library/LuaJIT/BuildLuaJIT.ps1`.
   - `MuClient/Data/Custom/Scripts/UI/`: scripts de interface empacotados em `.usc` usando a chave `LuaUIScriptKey` (`PluginSettings.ini`).
   - `MuClient/Data/Custom/Scripts/Game/`: scripts de mapas (`Maps/<id>.gsc`) e monstros (`Monsters/<id>.gsc`) empacotados usando `LuaGameScriptKey`. Executam em um estado Lua sandboxed separado da UI e reconstruído a cada troca de mapa.
   - `MuClient/Data/Custom/Scripts/ExpToolTip.lsc`: formato legado `.lsc`.
   - **Modo Desenvolvedor:** com `ClientDevMode = 1` e a conta listada em `DevModeAccounts` (`PluginSettings.ini`), o cliente carrega arquivos `.lua` não criptografados, habilita hot-reload com `F9` e exibe o console de debug (que pode ser suprimido localmente em `MuClient/config.ini` via `[Lua] DisableDebugConsole = 1`).
   - **Produção:** remova todos os arquivos `.lua` soltos do cliente distribuído aos jogadores; envie apenas `.usc`, `.gsc` e `.lsc` criptografados.

---

## Compilação (Build)

### Pré-requisitos

- **Visual Studio 2022** ou **Visual Studio Build Tools** com:
  - Platform Toolset **v143** (MSVC C++)
  - **Windows 10 SDK** (`10.0`)
  - Ferramentas de build para **x64** e **x86** (obrigatório `vcvars32.bat` para o passo de build do LuaJIT na `ClientDLL`)
- **PowerShell** (usado pelo `CustomBuild` do LuaJIT em `IGC_DLL.vcxproj`)
- Dependências já incluídas em `zSources/Library/` e `zSources/ClientDLL/FreeType/`.

### Aviso Importante sobre `OutDir` e ABI

1. **Diretório de saída (`<OutDir>`) nos `.vcxproj`:** os 3 projetos do servidor (`DataServer`, `ConnectServer`, `GameServer`) gravam em `C:\MuServer\` (com `<PostBuildEvent>` espelhando os `.exe` para `1. DataServer_BattleCore\` e `4..9. GameServer_*`), enquanto `IGC_DLL.vcxproj` grava em `MuClient\IGC.dll`.
2. **`IGC.DLL` (`ClientDLL`) — Regra crítica:** compilar **sempre** para `Win32` (x86). Tanto `Debug` quanto `Release` utilizam `/MD` (`MultiThreadedDLL`) e `NDEBUG` porque o `main.exe` passa objetos `std::string` em layout Release pelos hooks. Não altere para `/MDd`. Além disso, não sobrescreva `IntDir` ao compilar `IGC_DLL.vcxproj`, pois `BuildLuaJIT.ps1` valida o caminho intermediário exato `zSources\ClientDLL\<Configuration>\LuaJIT`.

### Comandos de Build via PowerShell (`MSBuild.exe`)

Execute a partir da raiz do workspace (`d:\WorkSpace\MuOnline\01-MuServerS22 Part 1-1`):

```powershell
# Compilar servidor (Release|x64) -> C:\MuServer\..., copiar dados de MuServer\ e validar SHA-256 + 9 .exe
powershell -NoProfile -ExecutionPolicy Bypass -File "Tools\Sync-MuServer.ps1" -Build

# MSBuild direto (garantindo toolset v143)
$msbuild = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -all -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -find "MSBuild\**\Bin\MSBuild.exe" | Where-Object {
    $root = Split-Path (Split-Path (Split-Path $_ -Parent) -Parent) -Parent
    Get-ChildItem -Path (Join-Path $root "Microsoft\VC") -Filter "v143" -Directory -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
} | Select-Object -First 1

# 1. DataServer (x64 -> C:\MuServer\1. DataServer\ + espelho em 1. DataServer_BattleCore\)
& $msbuild "zSources\DataServer\DataServer.vcxproj" /m /p:Configuration=Release /p:Platform=x64

# 2. ConnectServer (x64 -> C:\MuServer\2. ConnectServer\)
& $msbuild "zSources\ConnectServer\ConnectServer.vcxproj" /m /p:Configuration=Release /p:Platform=x64

# 3. GameServer (x64 -> C:\MuServer\3. GameServer_Regular\ + espelhos em 4..9. GameServer_*)
& $msbuild "zSources\GameServer\GameServer.vcxproj" /m /p:Configuration=Release /p:Platform=x64

# 4. ClientDLL (Win32 obrigatório) -> gera IGC.dll
& $msbuild "zSources\ClientDLL\IGC_DLL.vcxproj" /m /p:Configuration=Release /p:Platform=Win32 /p:OutDir="$PWD\MuClient\"
```

### Atualização da `IGC_DLL.sln` com REA e Wiki de Binários

- Os binários `zSources/dump/IGC_dump.dll` (base `0x10CF0000`, `22.1.1.0 S`) e `MuClient/unpacked_main.exe` (~96,22 MB, Part 1-1) servem como referência conjunta para atualizar, confirmar hooks/endereços/structs e manter paridade da `ClientDLL` (`zSources/IGC_DLL.sln`) utilizando o fluxo de engenharia reversa com **REA** (`reverse-engineer-anything`). Os binários atualizados do pacote Part 1-3 (`MuClient/IGC.dll` `22.13.0+13` e `MuClient/main.exe` `1.21.25.0`) ainda aguardam novo dump/validação cruzada via REA.
- Consulte sempre [wiki/INDEX.md](wiki/INDEX.md) antes de iniciar uma análise para reaproveitar endereços, offsets, structs e hooks já localizados, e registre em `wiki/` ([wiki/IGC_DLL.md](wiki/IGC_DLL.md) e [wiki/Main_EXE.md](wiki/Main_EXE.md)) todas as novas confirmações e descobertas relacionadas a `.exe` e `.dll` seguindo [wiki/TEMPLATE.md](wiki/TEMPLATE.md).
- Ao atualizar funções ou hooks em `zSources/ClientDLL/`, confirme o alvo em `MuClient/unpacked_main.exe`, mantenha os comentários com os endereços correspondentes do dump (`// dump ...`) para rastreabilidade e valide a compilação em `Win32` (`/MD`, `NDEBUG`) via `MSBuild.exe`.

---

## Configuração Inicial do Servidor

Antes de rodar o servidor em ambiente real ou de testes, revise os seguintes placeholders e parâmetros:

1. **IP Público (`PUBLIC_IP`):** substitua `PUBLIC_IP` pelo IP/domínio desejado em:
   - `MuServer/1. DataServer/config.ini` (`ChatServerIP`)
   - `MuServer/2. ConnectServer/ServerList.xml` (`IP="..."`)
   - `MuServer/Data/MapServerInfo.xml` (`IP="..."`)
2. **Banco de Dados SQL Server (`SQL_INSTANCE\IP`, `DB_USER`, `DB_PASSWD`, `Driver`):**
   - Crie os bancos executando `Database\Install-Databases.ps1` (e os scripts opcionais `CoinExchange.sql` / `SkinShop.sql` em `MuServer/Data/Plugins/LuaAPI/SQL Scripts/`).
   - Configure credenciais (e opcionalmente `Driver =` para forçar o driver ODBC) em `MuServer/1. DataServer/config.ini`, `MuServer/1. DataServer_BattleCore/config.ini` e `MuServer/7. ChatServer/config.ini` *(salvar em **UTF-8 sem BOM**)*.
   - Em `1. DataServer/config.ini` e `1. DataServer_BattleCore/config.ini`, `AutoCreateAccount = 1` habilita criação automática de contas no primeiro login (use `0` em produção).
3. **Versão e Serial do Cliente:** mantenha `ClientVersion = 1.00.00` e `ClientSerial = PoweredByIGCN800` em `MuServer/Data/Common.ini` sincronizados com o `ServerInfo.bmd` do cliente.
4. **Chaves de Script Lua (`MuServer/Data/Plugins/PluginSettings.ini`):** configure `LuaUIScriptKey` e `LuaGameScriptKey` (32 caracteres) com as mesmas chaves usadas para criptografar os `.usc` e `.gsc` do cliente. Em produção, defina `ClientDevMode = 0` e limpe `DevModeAccounts`.
5. **Regra de XML:** os arquivos XML da suíte IGCN não toleram comentários dentro de tags (`STRICTLY NO COMMENTS INSIDE TAGS`).
