@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title Qwen4 Turbo Max - INSTALLER
echo.
echo ====================================================
echo   FUTURE DIFFUSION
echo   QWEN4 TURBO MAX - LOW VRAM EDITION
echo   INSTALADOR / INSTALLER
echo ====================================================
echo.

if not exist "scripts\install.ps1" (
    echo [FAIL] No se encontro scripts\install.ps1
    echo.
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1"
set "RC=%ERRORLEVEL%"
echo.
echo [install] codigo de salida: %RC%
if %RC% neq 0 (
    echo.
    echo La instalacion no se completo. Revise los mensajes anteriores.
    pause
)
exit /b %RC%
