@echo off
setlocal
cd /d "%~dp0"

echo ==============================================================
echo   DeepSeek Harness - One-Click Setup  (one-click configure)
echo ==============================================================

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\setup.ps1" %*
if errorlevel 1 (
  echo.
  echo [ERROR] Setup failed - see the messages above.
  pause
  exit /b 1
)

echo.
echo ==============================================================
echo   Done! The Web UI is ready in your browser.
echo   URL: http://127.0.0.1:3080
echo   You can close this window; the server keeps running.
echo   To stop the server later, run Stop.bat
echo ==============================================================
pause
