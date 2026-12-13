@echo off
rem Inicio rapido para Windows: invoca start.ps1 con los mismos argumentos.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start.ps1" %*
set "EXITCODE=%ERRORLEVEL%"
echo %CMDCMDLINE% | find /i "/c" >nul
if not errorlevel 1 pause
exit /b %EXITCODE%
