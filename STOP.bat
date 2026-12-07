@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title Qwen4 Turbo Max - STOP
echo.
echo ====================================================
echo   FUTURE DIFFUSION
echo   QWEN4 TURBO MAX - LOW VRAM EDITION
echo   STOP / DETENER SERVIDOR
echo ====================================================
echo.

if not exist "scripts\stop.ps1" (
    echo [FAIL] No se encontro scripts\stop.ps1
    echo.
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\stop.ps1"
set "RC=%ERRORLEVEL%"
echo.
echo [stop] codigo de salida: %RC%
exit /b %RC%
