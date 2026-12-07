@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title Qwen4 Turbo Max - BENCHMARK
echo.
echo ====================================================
echo   FUTURE DIFFUSION
echo   QWEN4 TURBO MAX - LOW VRAM EDITION
echo   BENCHMARK / PRUEBA DE RENDIMIENTO
echo ====================================================
echo.

if not exist "scripts\benchmark.ps1" (
    echo [FAIL] No se encontro scripts\benchmark.ps1
    echo.
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\benchmark.ps1"
set "RC=%ERRORLEVEL%"
echo.
echo [benchmark] codigo de salida: %RC%
if %RC% neq 0 pause
exit /b %RC%
