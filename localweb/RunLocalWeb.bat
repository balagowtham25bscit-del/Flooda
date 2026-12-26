@echo off
title FLOODA Local Web Launcher (iPhone 16 Pro Max)
setlocal

set "ROOT_DIR=%~dp0.."
for %%I in ("%ROOT_DIR%") do set "ROOT_DIR=%%~fI"

set "BACKEND_EXE=%ROOT_DIR%\backend\build\flooda_server.exe"
set "BACKEND_DB=%ROOT_DIR%\database\flooda.db"
set "FRONTEND_DIR=%ROOT_DIR%\frontend"
set "LOCALWEB_DIR=%~dp0"

echo ==================================================
echo   FLOODA - Starting Backend + Flutter Web + iPhone Frame
echo ==================================================

REM 1. Ensure C++ backend executable exists
if not exist "%BACKEND_EXE%" (
    echo Backend executable not found. Building with CMake...
    cmake -S "%ROOT_DIR%\backend" -B "%ROOT_DIR%\backend\build" -G Ninja
    if errorlevel 1 (
        echo [ERROR] CMake configure failed.
        pause
        exit /b 1
    )
    cmake --build "%ROOT_DIR%\backend\build"
    if errorlevel 1 (
        echo [ERROR] C++ backend build failed.
        pause
        exit /b 1
    )
)

REM 2. Start C++ Crow REST API backend in a separate window
echo Starting C++ REST API on http://127.0.0.1:8080 ...
start "FLOODA C++ Backend" cmd /k ""%BACKEND_EXE%" --port 8080 --db "%BACKEND_DB%""

timeout /t 2 /nobreak >nul

REM 3. Locate Flutter CLI
set "FLUTTER_CMD=flutter"
where flutter >nul 2>nul
if errorlevel 1 (
    if exist "C:\src\flutter\bin\flutter.bat" (
        set "FLUTTER_CMD=C:\src\flutter\bin\flutter.bat"
    ) else (
        echo [ERROR] Flutter CLI not found in PATH or C:\src\flutter\bin.
        pause
        exit /b 1
    )
)

REM 4. Start iPhone 16 Pro Max frame server (port 8086) and open browser
where python >nul 2>nul
if %ERRORLEVEL%==0 (
    echo Starting iPhone 16 Pro Max frame on http://127.0.0.1:8086/iphone_frame.html ...
    start "FLOODA iPhone Frame Server" cmd /c "cd /d "%LOCALWEB_DIR%" && python -m http.server 8086"
    timeout /t 1 /nobreak >nul
    start "" "http://127.0.0.1:8086/iphone_frame.html"
) else (
    echo Python not found; opening iphone_frame.html directly...
    start "" "%LOCALWEB_DIR%iphone_frame.html"
)

REM 5. Start Flutter Web server on port 8085 connected to C++ backend
echo Starting Flutter Web server on http://127.0.0.1:8085 ...
cd /d "%FRONTEND_DIR%"
call "%FLUTTER_CMD%" run -d web-server --web-port 8085 --dart-define=FLOODA_API_URL=http://127.0.0.1:8080
