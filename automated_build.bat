@echo off
REM ========================================
REM LUMO V3 - AUTOMATED BUILD SCRIPT (BAT)
REM ========================================
REM Çift tıkla çalıştır
REM ========================================

echo.
echo ========================================
echo    LUMO V3 - AUTOMATED BUILD
echo ========================================
echo.

REM Run PowerShell script
powershell -ExecutionPolicy Bypass -File "%~dp0automated_build.ps1"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo    BUILD SUCCESSFUL!
    echo ========================================
) else (
    echo.
    echo ========================================
    echo    BUILD FAILED!
    echo ========================================
)

pause
