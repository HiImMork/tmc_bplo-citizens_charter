@echo off
rem Serves THIS folder on this machine only, and restarts the server if it ever stops.
rem   run-server.bat        shows the server output in this window (for testing)
rem   run-server.bat log    writes the output to server.log (used by start-kiosk.bat)
setlocal
call "%~dp0kiosk-config.bat" || exit /b 1
cd /d "%~dp0"

echo Python: %PY%
"%PY%" --version
echo Serving %CD% at %URL%
echo Press Ctrl+C to stop.

:loop
if /i "%~1"=="log" goto logged
"%PY%" -m http.server %PORT% --bind 127.0.0.1
goto again
:logged
"%PY%" -m http.server %PORT% --bind 127.0.0.1 >> "%~dp0server.log" 2>&1
:again
timeout /t 5 /nobreak >nul
goto loop