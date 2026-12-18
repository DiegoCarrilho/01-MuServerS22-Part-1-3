@echo off
setlocal
set "SCRIPT=%~dp0serverinfo_editor.py"
set "DEFAULT_BMD=%~dp0..\..\MuClient\Data\Local\ServerInfo.bmd"

where pythonw >nul 2>&1
if %errorlevel%==0 (
    start "" pythonw "%SCRIPT%" "%DEFAULT_BMD%"
    exit /b 0
)

python "%SCRIPT%" "%DEFAULT_BMD%"
endlocal
