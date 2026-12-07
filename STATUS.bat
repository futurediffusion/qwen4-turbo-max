@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title Qwen4 Turbo Max - STATUS
echo.
echo ====================================================
echo   FUTURE DIFFUSION
echo   QWEN4 TURBO MAX - LOW VRAM EDITION
echo   STATUS / ESTADO
echo ====================================================
echo.

if not exist "scripts\status.ps1" (
    echo [FAIL] No se encontro scripts\status.ps1
    echo.
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\status.ps1"
set "RC=%ERRORLEVEL%"
echo.
echo [status] codigo de salida: %RC%
exit /b %RC%
