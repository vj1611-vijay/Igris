@echo off
setlocal
title IGRIS - VRDS
cd /d "%~dp0"
set "IGRIS_MODEL_PROVIDER=ollama"
set "IGRIS_OLLAMA_MODEL=qwen3.5:2b"
where py >nul 2>nul
if errorlevel 1 (
  echo Python Launcher was not found. Install Python 3.11 or newer, then try again.
  pause
  exit /b 1
)
py -3 -m igris.app
if errorlevel 1 (
  echo.
  echo IGRIS could not start. Read the message above, then press any key to close.
  pause
)
