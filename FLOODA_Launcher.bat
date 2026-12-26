@echo off
title FLOODA - Main Project Launcher
setlocal

set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"

:menu
cls
echo ============================================================
echo    FLOODA - Flood Preparation ^& Disaster Management
echo ============================================================
echo.
echo   [1] Launch Interactive iPhone Preview (preview\RunPreview.bat)
echo   [2] Launch Local Web App + C++ Backend (localweb\RunLocalWeb.bat)
echo   [3] Open Downloadable Android APK Folder (FLOOD.apk)
echo   [4] Run Full Validation Checks (Backend + Flutter Tests)
echo   [5] Exit
echo.
set /p "choice=Select an option (1-5): "

if "%choice%"=="1" (
    call "%ROOT_DIR%\preview\RunPreview.bat"
    goto menu
)
if "%choice%"=="2" (
    call "%ROOT_DIR%\localweb\RunLocalWeb.bat"
    goto menu
)
if "%choice%"=="3" (
    if exist "%ROOT_DIR%\downloadable-application\FLOOD.apk" (
        explorer.exe /select,"%ROOT_DIR%\downloadable-application\FLOOD.apk"
    ) else (
        explorer.exe "%ROOT_DIR%\downloadable-application"
    )
    goto menu
)
if "%choice%"=="4" (
    powershell -ExecutionPolicy Bypass -File "%ROOT_DIR%\scripts\run_all_checks.ps1"
    pause
    goto menu
)
if "%choice%"=="5" (
    exit /b 0
)

echo Invalid selection. Please choose 1-5.
timeout /t 2 >nul
goto menu
