$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
Write-Host "=== 1. C++ Backend Build & Check ===" -ForegroundColor Cyan
cmake -S "$RootDir\backend" -B "$RootDir\backend\build" -G Ninja
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
cmake --build "$RootDir\backend\build"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& "$RootDir\backend\build\flooda_server.exe" --check
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "`n=== 2. Flutter Analyze & Tests ===" -ForegroundColor Cyan
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    if (Test-Path "C:\src\flutter\bin\flutter.bat") {
        $env:Path = "C:\src\flutter\bin;" + $env:Path
    }
}
Push-Location "$RootDir\frontend"
try {
    flutter analyze
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    flutter test
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}

Write-Host "`nAll FLOODA backend and frontend checks passed!" -ForegroundColor Green
