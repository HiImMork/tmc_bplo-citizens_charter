@echo off
rem ===== Shared settings for ALL kiosk scripts. Edit the paths here, and only here. =====
@REM  Make sure to uncomment the line below and delete lines 3 and 5.
@REM  set "PY=C:\Program Files\Python\python.exe"
set "PY=C:\Program Files\Python315\python.exe"

set "EDGE=C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
set "PORT=8080"
rem =====================================================================================
set "URL=http://127.0.0.1:%PORT%/"

if exist "%PY%" exit /b 0
echo [ERROR] Python was not found at: %PY%
echo Edit the PY line in kiosk-config.bat so it points to your python.exe.
pause
exit /b 1
