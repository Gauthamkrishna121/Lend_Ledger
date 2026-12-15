@echo off
title LendLedger Launcher
echo Starting LendLedger Backend (FastAPI)...
start "LendLedger Backend" cmd /k "cd /d "%~dp0backend" && .venv\Scripts\python.exe -m uvicorn app.main:app --reload"

timeout /t 3 /nobreak >nul

echo Starting LendLedger Frontend (Flutter Chrome)...
start "LendLedger Frontend" cmd /k "cd /d "%~dp0" && "C:\Program Files\flutter\bin\flutter.bat" run -d chrome"

echo Both Backend and Frontend are starting!
