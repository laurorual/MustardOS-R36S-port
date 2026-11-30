@echo off
rem SPDX-License-Identifier: MIT
rem MustardOS for R36S/R35S (unofficial port): choose your console model.
rem Double-click it on the card's boot partition. It writes model.txt next
rem to itself; the console applies it at its next start (it restarts once
rem by itself). EXPERIMENTAL: only the R36S-V12 Panel 0 / R35S is tested.
rem M22: models.txt's third column names the model's U-Boot control DTB;
rem it is copied over rk3326-muos-r35s-panel0-uboot.dtb (the file U-Boot
rem loads) before model.txt is written.
setlocal EnableDelayedExpansion
cd /d "%~dp0"
if not exist models.txt (
    echo models.txt not found: run this from the card's boot partition.
    pause
    exit /b 1
)
echo MustardOS for R36S/R35S: console model
echo.
if exist model.txt (
    set /p cur=<model.txt
    echo Current choice: !cur!
) else (
    echo Current choice: none ^(the console keeps its model^)
)
if exist model.txt.failed echo Note: the console did not accept the model in model.txt.failed.
if exist model.txt.unknown echo Note: the console did not know the model in model.txt.unknown.
echo.
set i=0
for /f "usebackq tokens=1,2,3 delims=	" %%a in ("models.txt") do (
    set /a i+=1
    set "id!i!=%%a"
    set "name!i!=%%b"
    set "ub!i!=%%c"
    echo   !i!  %%b
)
echo.
set "n="
set /p n=Number of your model (Enter = cancel):
if "%n%"=="" (
    echo Nothing changed.
    pause
    exit /b 0
)
set "id=!id%n%!"
set "name=!name%n%!"
set "ub=!ub%n%!"
if "%id%"=="" (
    echo No model %n%. Nothing changed.
    pause
    exit /b 1
)
set "uc=rk3326-muos-r35s-panel0-uboot.dtb"
if not "%ub%"=="" (
    if not exist "%ub%" (
        echo %ub% not found. Nothing changed.
        pause
        exit /b 1
    )
    fc /b "%ub%" "%uc%" >nul 2>&1
    if errorlevel 1 (
        copy /y /b "%ub%" "%uc%.tmp" >nul 2>&1
        fc /b "%ub%" "%uc%.tmp" >nul 2>&1 || goto copyfail
        move /y "%uc%.tmp" "%uc%" >nul 2>&1 || goto copyfail
        fc /b "%ub%" "%uc%" >nul 2>&1 || goto copyfail
    )
)
> model.txt echo %id%
if exist model.txt.failed del model.txt.failed
if exist model.txt.unknown del model.txt.unknown
echo.
echo Chosen: %name%
echo Eject the card, put it in slot 1 and power on. The console restarts
echo once by itself to apply it. If the screen then stays black or wrong,
echo run this again and pick another model or the default. A start that
echo freezes before the menu goes back to the previous model by itself:
echo hold Power to turn it off, then on again.
echo On a clone the first start stays black for about 30 seconds and then
echo restarts by itself: don't press any button until the picture appears.
pause
exit /b 0
:copyfail
if exist "%uc%.tmp" del "%uc%.tmp"
echo Could not copy %ub%. Nothing changed: check the card and run this again.
pause
exit /b 1
