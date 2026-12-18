param(
    [string]$ServerInstance = "(localdb)\MSSQLLocalDB",
    [string]$User = "",
    [string]$Password = "",
    [switch]$SkipCoinExchange
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Invoke-SqlFile {
    param(
        [string]$Database,
        [string]$ScriptPath
    )

    if (-not (Test-Path -LiteralPath $ScriptPath)) {
        throw "Script SQL nao encontrado: $ScriptPath"
    }

    $args = @("-S", $ServerInstance, "-d", $Database, "-b", "-I", "-i", $ScriptPath)
    if ($User -ne "") {
        $args += @("-U", $User, "-P", $Password)
    } else {
        $args += @("-E")
    }

    $fileName = Split-Path $ScriptPath -Leaf
    Write-Host "  -> [$Database] $fileName"
    & sqlcmd @args
    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao executar '$fileName' no banco '$Database' (exit code $LASTEXITCODE)."
    }
}

$scriptDir = $PSScriptRoot
$repoRoot = Split-Path $scriptDir -Parent

Write-Host "=== Instalando bancos MU Online S22 em '$ServerInstance' ==="

# 1. Criar os 5 bancos
Invoke-SqlFile -Database "master" -ScriptPath (Join-Path $scriptDir "00_CreateDatabases.sql")

# 2. AccountDB (MuOnline e Me_MuOnline)
foreach ($db in @("MuOnline", "Me_MuOnline")) {
    Invoke-SqlFile -Database $db -ScriptPath (Join-Path $scriptDir "01_AccountDB_Schema.sql")
}

# 3. CharacterDB (MuOnline e BattleCore)
foreach ($db in @("MuOnline", "BattleCore")) {
    Invoke-SqlFile -Database $db -ScriptPath (Join-Path $scriptDir "02_CharacterDB_Tables_Core.sql")
    Invoke-SqlFile -Database $db -ScriptPath (Join-Path $scriptDir "03_CharacterDB_Tables_S22.sql")
    Invoke-SqlFile -Database $db -ScriptPath (Join-Path $scriptDir "04_CharacterDB_Procs_Core.sql")
    Invoke-SqlFile -Database $db -ScriptPath (Join-Path $scriptDir "05_CharacterDB_Procs_S22.sql")
}

# 4. EventDB (Events e BattleCore)
foreach ($db in @("Events", "BattleCore")) {
    Invoke-SqlFile -Database $db -ScriptPath (Join-Path $scriptDir "06_EventsDB_Schema.sql")
}

# 5. RankingDB (Ranking e BattleCore)
foreach ($db in @("Ranking", "BattleCore")) {
    Invoke-SqlFile -Database $db -ScriptPath (Join-Path $scriptDir "07_RankingDB_Schema.sql")
}

# 6. Seeds obrigatorios multi-DB
Invoke-SqlFile -Database "master" -ScriptPath (Join-Path $scriptDir "08_Seed_DefaultData.sql")

# 7. Plugin Lua CoinExchange (em MuOnline)
if (-not $SkipCoinExchange) {
    $coinSql = Join-Path $repoRoot "MuServer\Data\Plugins\LuaAPI\SQL Scripts\CoinExchange.sql"
    if (Test-Path -LiteralPath $coinSql) {
        Invoke-SqlFile -Database "MuOnline" -ScriptPath $coinSql
    }
}

Write-Host "`n=== Instalacao concluida com sucesso! ==="
exit 0
