@echo off
setlocal
cd /d "%~dp0"
echo Stopping DeepSeek Harness server...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\stop-server.ps1"
pause
