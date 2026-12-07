@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title Qwen4 Turbo Max - START
echo.
echo ====================================================
echo   FUTURE DIFFUSION
echo   QWEN4 TURBO MAX - LOW VRAM EDITION
echo   START / INICIAR (TURBO MAX 32K)
echo ====================================================
echo.

if not exist "scripts\start.ps1" (
    echo [FAIL] No se encontro scripts\start.ps1
    echo.
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start.ps1"
set "RC=%ERRORLEVEL%"
echo.
echo [start] codigo de salida: %RC%
if %RC% neq 0 (
    echo.
    echo El servidor no pudo iniciarse. Revise los mensajes anteriores y el log de errores.
    pause
)
exit /b %RC%
