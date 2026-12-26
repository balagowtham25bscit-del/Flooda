@echo off
title FLOODA Interactive iPhone Preview
cd /d "%~dp0"

echo Starting FLOODA Interactive iPhone-Frame Preview...

where python >nul 2>nul
if %ERRORLEVEL%==0 (
    echo Serving at http://127.0.0.1:8090
    start "" "http://127.0.0.1:8090"
    python -m http.server 8090
) else (
    echo Python not found; opening preview directly in your default browser...
    start "" "%~dp0index.html"
)
