@echo off
setlocal

echo Checking if OmniRoute is already running...

REM Проверяем запущен ли процесс omniroute
tasklist /FI "IMAGENAME eq omniroute.exe" 2>nul | find /I "omniroute.exe" >nul 2>&1
if %errorlevel% == 0 (
    echo OmniRoute is already running. Skipping startup...
    goto check_ready
)

REM Также проверяем через порт - вдруг уже слушает
curl -s http://localhost:20128/v1 >nul 2>&1
if %errorlevel% == 0 (
    echo OmniRoute port is already active. Skipping startup...
    goto ready
)

echo OmniRoute is not running. Starting OmniRoute...
start "OmniRoute" cmd /k omniroute

:check_ready
set attempts=0
:wait_loop
set /a attempts+=1
if %attempts% gtr 30 (
    echo ERROR: OmniRoute did not respond in time!
    pause
    exit /b 1
)
curl -s http://localhost:20128/v1 >nul 2>&1
if errorlevel 1 (
    echo Waiting for OmniRoute... [%attempts%/30]
    timeout /t 1 >nul
    goto wait_loop
)

:ready
echo OmniRoute is ready!
endlocal
exit