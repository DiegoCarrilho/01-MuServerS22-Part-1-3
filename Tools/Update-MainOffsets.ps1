[CmdletBinding()]
param(
    [string]$TargetExe = "MuClient\unpacked_main.exe",
    [string]$Db = "Tools\MainSigDB.json",
    [string]$Report = "Tools\offset_report.json",
    [string]$CompareOpcodesFrom = "",
    [switch]$Apply,
    [switch]$Build
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $TargetExe)) {
    throw "Target binary not found: $TargetExe"
}
if (-not (Test-Path $Db)) {
    throw "Signature DB not found: $Db"
}

Write-Host "=== [1/4] Scanning offsets via MainSigMaker.py ===" -ForegroundColor Cyan
python "Tools\MainSigMaker.py" scan --db $Db --exe $TargetExe --out $Report
if ($LASTEXITCODE -ne 0) {
    throw "MainSigMaker.py scan failed (exit $LASTEXITCODE)"
}

if ($CompareOpcodesFrom) {
    if (-not (Test-Path $CompareOpcodesFrom)) {
        throw "CompareOpcodesFrom binary not found: $CompareOpcodesFrom"
    }
    Write-Host "`n=== [2/4] Checking S2C/C2S opcodes diff ===" -ForegroundColor Cyan
    python "Tools\MainSigMaker.py" opcodes --old $CompareOpcodesFrom --new $TargetExe --out "Tools\opcode_diff_report.json"
    if ($LASTEXITCODE -ne 0) {
        throw "MainSigMaker.py opcodes failed (exit $LASTEXITCODE)"
    }
}

if ($Apply) {
    Write-Host "`n=== [3/4] Applying resolved offsets to zSources\ClientDLL ===" -ForegroundColor Yellow
    python "Tools\MainSigMaker.py" apply --report $Report --src "zSources\ClientDLL" --write
} else {
    Write-Host "`n=== [3/4] Dry-run preview of offset replacements (pass -Apply to write) ===" -ForegroundColor Cyan
    python "Tools\MainSigMaker.py" apply --report $Report --src "zSources\ClientDLL"
}
if ($LASTEXITCODE -ne 0) {
    throw "MainSigMaker.py apply failed (exit $LASTEXITCODE)"
}

if ($Build) {
    Write-Host "`n=== [4/4] Building IGC_DLL.vcxproj (Release|Win32) ===" -ForegroundColor Cyan
    $mainProc = Get-Process -Name "main" -ErrorAction SilentlyContinue
    if ($mainProc) {
        throw "main.exe is currently running (PID: $($mainProc.Id -join ',')). Close it before building IGC.dll."
    }

    $msbuild = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -all -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -find "MSBuild\**\Bin\MSBuild.exe" | Where-Object {
        $root = Split-Path (Split-Path (Split-Path $_ -Parent) -Parent) -Parent
        Get-ChildItem -Path (Join-Path $root "Microsoft\VC") -Filter "v143" -Directory -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    } | Select-Object -First 1

    if (-not $msbuild) {
        throw "MSBuild.exe with toolset v143 not found."
    }

    $outDir = ("$PWD\MuClient\" -replace '\\', '/')
    & $msbuild "zSources\ClientDLL\IGC_DLL.vcxproj" /m /v:minimal /p:Configuration=Release /p:Platform=Win32 /p:OutDir="$outDir"
    if ($LASTEXITCODE -ne 0) {
        throw "MSBuild failed (exit $LASTEXITCODE)"
    }
    if (Test-Path "MuClient\IGC.bsc") {
        Remove-Item "MuClient\IGC.bsc" -Force
    }
    Get-Item "MuClient\IGC.dll" | Select-Object FullName, Length, LastWriteTime
}

Write-Host "`nDone." -ForegroundColor Green
