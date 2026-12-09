@echo off
setlocal enabledelayedexpansion

REM Universal upload script for esptool.
REM Expects variables from the wrapper:
REM   CHIP, BUILD_DIR, BOOT_ADDR, APP_ADDR, DEFAULT_PORT
REM Optional: PART_ADDR (not used here, kept for symmetry)
REM
REM Usage:
REM   upl.cmd                -> DEFAULT_PORT, mode default
REM   upl.cmd COM7           -> COM7, mode default
REM   upl.cmd COM7 fast      -> COM7, mode fast
REM   upl.cmd erase          -> DEFAULT_PORT, mode erase
REM
REM Parser-safe design: no parenthesized blocks, no dots in echoed text.
REM Reason: cmd.exe parses a whole IF/ELSE construct before running it, and
REM parentheses or dots inside the construct break the parser.

if not defined CHIP goto :err_chip
if not defined BUILD_DIR goto :err_builddir
if not defined BOOT_ADDR goto :err_boot
if not defined APP_ADDR goto :err_app
if not defined DEFAULT_PORT set "DEFAULT_PORT=COM3"

set "PORT="
set "MODE="
set "IS_PORT=0"
set "ARG1=%~1"
if not defined ARG1 goto :use_default

echo(%ARG1%| findstr /i /r /c:"^COM[0-9][0-9]*$" >nul
if not errorlevel 1 set "IS_PORT=1"
if "%IS_PORT%"=="1" set "PORT=%ARG1%"
if "%IS_PORT%"=="1" set "MODE=%~2"
if "%IS_PORT%"=="0" set "MODE=%ARG1%"
goto :args_done

:use_default
set "PORT=%DEFAULT_PORT%"

:args_done
if not defined PORT set "PORT=%DEFAULT_PORT%"
if not defined MODE set "MODE=default"
echo Port: %PORT%, mode: %MODE%

set "INO_FILE="
for %%F in (*.ino) do (
    set "INO_FILE=%%~nF"
    goto :found_ino
)
:found_ino
if not defined INO_FILE goto :err_noino

set "APP_BIN=%BUILD_DIR%\%INO_FILE%.ino.bin"
set "FULL_BIN=%BUILD_DIR%\%INO_FILE%_full.bin"

if /i "%MODE%"=="fast" goto :mode_fast
if /i "%MODE%"=="erase" goto :mode_erase
if /i "%MODE%"=="default" goto :mode_default
echo [ERROR] Unknown mode: %MODE%
echo         Use: default, fast or erase
echo         Example: upl.cmd COM3 fast
exit /b 1

:mode_fast
if not exist "%APP_BIN%" goto :err_no_app
echo Fast flashing app: %APP_BIN%
esptool --chip %CHIP% --port %PORT% write-flash %APP_ADDR% "%APP_BIN%"
if errorlevel 1 goto :err_flash
goto :ok

:mode_erase
if not exist "%FULL_BIN%" goto :err_no_full
echo Erase chip: %CHIP%
esptool --chip %CHIP% --port %PORT% erase-flash
if errorlevel 1 goto :err_erase
echo Flashing full image: %FULL_BIN%
esptool --chip %CHIP% --port %PORT% write-flash %BOOT_ADDR% "%FULL_BIN%"
if errorlevel 1 goto :err_flash
goto :ok

:mode_default
if not exist "%FULL_BIN%" goto :err_no_full
echo Flashing full image: %FULL_BIN%
esptool --chip %CHIP% --port %PORT% write-flash %BOOT_ADDR% "%FULL_BIN%"
if errorlevel 1 goto :err_flash
goto :ok

:ok
echo Done.
exit /b 0

:err_chip
echo [ERROR] CHIP is not set
exit /b 1

:err_builddir
echo [ERROR] BUILD_DIR is not set
exit /b 1

:err_boot
echo [ERROR] BOOT_ADDR is not set
exit /b 1

:err_app
echo [ERROR] APP_ADDR is not set
exit /b 1

:err_noino
echo [ERROR] No .ino file found in current directory.
exit /b 1

:err_no_app
echo [ERROR] Missing "%APP_BIN%"
echo         Run comp first.
exit /b 1

:err_no_full
echo [ERROR] Missing "%FULL_BIN%"
echo         Run comp first.
exit /b 1

:err_erase
echo [ERROR] Erase failed.
echo         Make sure esptool is in PATH: run install_helpers.cmd
exit /b 1

:err_flash
echo [ERROR] Flashing failed.
echo         Make sure esptool is in PATH: run install_helpers.cmd
echo         Check the COM port and close programs that hold it.
exit /b 1
