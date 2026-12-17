@echo off
rem Starts the local server (if needed), waits for it, then opens Edge in kiosk mode.
setlocal
set "URL=http://127.0.0.1:8080/"
set "EDGE=C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
set "PROFILE=%~dp0edge-profile"

if not exist "%EDGE%" (echo [ERROR] Edge not found at: %EDGE% & echo Edit the EDGE line in this file. & pause & exit /b 1)
if not exist "%~dp0index.html" (echo [ERROR] index.html not found next to this script: %~dp0 & pause & exit /b 1)

echo Closing any previous Edge session...
taskkill /im msedge.exe /f >nul 2>&1

curl.exe -s -o nul --max-time 2 %URL% && goto launch

echo Starting server...
start "KioskServer" /min "%~dp0run-server.bat"

set /a tries=0
:wait
curl.exe -s -o nul --max-time 2 %URL% && goto launch
set /a tries+=1
if %tries% GEQ 30 goto fail
timeout /t 1 /nobreak >nul
goto wait

:fail
echo [ERROR] The server did not respond at %URL% after 30 seconds.
echo Open server.log in this folder to see why. Usual causes: Python not found, or port 8080 already in use.
echo If Python was not found, run run-server.bat by itself and follow its message.
pause
exit /b 1

:launch
echo Server is up. Launching Edge...
@REM  start "" "%EDGE%" --kiosk "%URL%" --edge-kiosk-type=fullscreen --no-first-run --user-data-dir="%PROFILE%" --disk-cache-size=1 --disable-pinch --overscroll-history-navigation=0
