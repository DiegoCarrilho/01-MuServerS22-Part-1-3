# DataServer_EXE (`IGC.DataServer.exe`)

Catálogo de endereços, protocolos internos e estruturas do **DataServer** (`zSources/DataServer/`).

---

## Metadados do Binário

- **Projeto C++:** `zSources/DataServer/DataServer.vcxproj` (`zSources/DataServer.sln`)
- **Versão / Build:** `22.1.1.0` (`DATASERVER_VERSION`) — *dados/configs em `MuServer/` atualizados para **Season 22 Part 1-3**, enquanto o projeto C++ permanece na base `22.1.1.0`*
- **Arquitetura / ABI:** `x64`, `stdcpp17`, `/MTd` (Debug) / `/MT` (Release, com `Optimization=Disabled` e macro `EF`), ODBC (`odbc32.lib`, `odbccp32.lib`), Boost `1.63`
- **Módulos internos:** JoinServer, DataServer e ExDataServer (suporta modo `IsBattleCoreServer = 1`)

---

## Pontos Confirmados no Código-Fonte

- **String de versão:** `"22.1.1.0"` definida em `zSources/DataServer/StdAfx.h` (`DATASERVER_VERSION`).
- **Principais arquivos de protocolo:** `ProtocolCore.cpp`, `DSprotocol.cpp`, `DSprotocol2.cpp`, `DSprotocol2_C3.cpp`, `DSprotocolExt*.cpp`, `EDSprotocol.cpp`, `Sprotocol.cpp`, `Fprotocol.cpp`.

---

## Funções, Globais e Opcodes a Catalogar

> **Instrução:** registre aqui quaisquer endereços, structs de pacotes ou queries SQL mapeadas durante análises do `IGC.DataServer.exe` seguindo [TEMPLATE.md](TEMPLATE.md).
