@echo off
rem Usage:
rem   start-kiosk.bat               make sure the server is running, then open Edge in kiosk mode
rem   start-kiosk.bat server        run the server in this window (for testing)
rem   start-kiosk.bat server log    run the server with output going to server.log (used internally)
setlocal

rem ===== SETTINGS: edit the paths here, and only here =====
set "PY=C:\Program Files\Python315\pythonw.exe"
set "EDGE=C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
set "PORT=8080"
rem ========================================================
set "URL=http://127.0.0.1:%PORT%/"
set "PROFILE=%~dp0edge-profile"

if not exist "%PY%" goto nopy
if /i "%~1"=="server" goto server
if not exist "%EDGE%" goto noedge
if not exist "%~dp0index.html" goto noindex

rem --- 1. Is the server already running? If not, start it (hidden) and wait for it ---
call :probe && goto launch
echo Server is not running. Starting it...
start "KioskServer" /min "%~f0" server log

set /a tries=0
:wait
call :probe && goto launch
set /a tries+=1
if %tries% GEQ 30 goto fail
ping -n 2 127.0.0.1 >nul
goto wait

rem --- 2. Open Edge ---
:launch
echo Server is up at %URL%
echo Closing any previous Edge session...
taskkill /im msedge.exe /f >nul 2>&1
echo Launching Edge...
start "" "%EDGE%" --kiosk "%URL%" --edge-kiosk-type=fullscreen --no-first-run --user-data-dir="%PROFILE%" --disk-cache-size=1 --disable-pinch --overscroll-history-navigation=0
exit /b 0

rem --- Server mode: serves this folder on this machine only, and restarts if it ever stops ---
:server
cd /d "%~dp0"
echo Python: %PY%
"%PY%" --version
echo Serving %CD% at %URL%
:loop
if /i "%~2"=="log" goto logged
"%PY%" -m http.server %PORT% --bind 127.0.0.1
goto again
:logged
"%PY%" -m http.server %PORT% --bind 127.0.0.1 >> "%~dp0server.log" 2>&1
:again
ping -n 6 127.0.0.1 >nul
goto loop

:fail
echo [ERROR] The server did not respond at %URL% after 30 seconds.
echo Python in use: %PY%
echo Usual causes: port %PORT% already in use, or Python blocked on this machine.
if exist "%~dp0server.log" echo Contents of server.log:
if exist "%~dp0server.log" type "%~dp0server.log"
pause
exit /b 1

:nopy
echo [ERROR] Python not found at: %PY%
echo Edit the PY line at the top of start-kiosk.bat.
pause
exit /b 1

:noedge
echo [ERROR] Edge not found at: %EDGE%
echo Edit the EDGE line at the top of start-kiosk.bat.
pause
exit /b 1

:noindex
echo [ERROR] index.html not found next to this script: %~dp0
pause
exit /b 1

:probe
rem Succeeds only if something is listening on the port. No proxy or curl involved.
"%PY%" -c "import socket; socket.create_connection(('127.0.0.1', %PORT%), 2).close()" >nul 2>&1
exit /b %errorlevel%
