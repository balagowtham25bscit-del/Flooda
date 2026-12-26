@echo off
title FLOODA - Rebuild Universal Release APK
setlocal

set "ROOT_DIR=%~dp0.."
for %%I in ("%ROOT_DIR%") do set "ROOT_DIR=%%~fI"

set "FLUTTER_CMD=flutter"
where flutter >nul 2>nul
if errorlevel 1 (
    if exist "C:\src\flutter\bin\flutter.bat" (
        set "FLUTTER_CMD=C:\src\flutter\bin\flutter.bat"
    ) else (
        echo [ERROR] Flutter CLI not found.
        pause
        exit /b 1
    )
)

cd /d "%ROOT_DIR%\frontend"
call "%FLUTTER_CMD%" build apk --release
if errorlevel 1 (
    echo [ERROR] Release APK build failed.
    pause
    exit /b 1
)

copy /Y "%ROOT_DIR%\frontend\build\app\outputs\flutter-apk\app-release.apk" "%~dp0Final_App.apk" >nul
copy /Y "%ROOT_DIR%\frontend\build\app\outputs\flutter-apk\app-release.apk" "%ROOT_DIR%\downloadable-application\FLOOD.apk" >nul

echo.
echo [SUCCESS] Universal Release APK rebuilt and saved to:
echo   %~dp0Final_App.apk
pause
