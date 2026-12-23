@echo off
setlocal
cd /d "%~dp0"
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:3000/' -TimeoutSec 2; if ($r.StatusCode -eq 200 -and $r.Content -match '<title>luma[.]bio</title>') { exit 0 } } catch {} ; exit 1"
if not errorlevel 1 (
    start "" "http://127.0.0.1:3000/"
    exit /b 0
)
powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 3000 -State Listen -ErrorAction SilentlyContinue) { exit 1 } else { exit 0 }"
if errorlevel 1 (
    echo Port 3000 is occupied by another application.
    echo Close that application before starting luma.bio.
    pause
    exit /b 1
)
if exist ".env" (
    node --env-file=".env" luma.mjs
) else (
    node luma.mjs
)
if errorlevel 1 pause
