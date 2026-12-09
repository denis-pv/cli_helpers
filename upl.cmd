@echo off
setlocal enabledelayedexpansion

REM Universal upload script.
REM Expects variables from the wrapper:
REM   CHIP, BUILD_DIR, BOOT_ADDR, APP_ADDR, DEFAULT_PORT
REM Optional: PART_ADDR (not used here, kept for symmetry)

if not defined CHIP         ( echo [ERROR] CHIP is not set & exit /b 1 )
if not defined BUILD_DIR    ( echo [ERROR] BUILD_DIR is not set & exit /b 1 )
if not defined BOOT_ADDR    ( echo [ERROR] BOOT_ADDR is not set & exit /b 1 )
if not defined APP_ADDR     ( echo [ERROR] APP_ADDR is not set & exit /b 1 )
if not defined DEFAULT_PORT set "DEFAULT_PORT=COM3"

set "PORT="
set "MODE="

if "%~1"=="" (
    set "PORT=%DEFAULT_PORT%"
    set "MODE=default"
    goto :args_done
)

echo %~1 | findstr /i "COM" >nul
if not errorlevel 1 (
    set "PORT=%~1"
    if not "%~2"=="" set "MODE=%~2"
) else (
    set "PORT=%DEFAULT_PORT%"
    set "MODE=%~1"
)

:args_done
if "%MODE%"=="" set "MODE=default"
echo Port: %PORT%, mode: %MODE%

set "INO_FILE="
for %%F in (*.ino) do (
    set "INO_FILE=%%~nF"
    goto :found_ino
)
:found_ino
if not defined INO_FILE (
    echo [ERROR] No .ino file found in current directory.
    exit /b 1
)

set "APP_BIN=%BUILD_DIR%\%INO_FILE%.ino.bin"
set "FULL_BIN=%BUILD_DIR%\%INO_FILE%_full.bin"

if /i "%MODE%"=="fast" (
    if not exist "%APP_BIN%" ( echo [ERROR] Missing %APP_BIN% & exit /b 1 )
) else (
    if not exist "%FULL_BIN%" ( echo [ERROR] Missing %FULL_BIN%, run comp first & exit /b 1 )
)

if /i "%MODE%"=="erase" (
    echo Erasing entire chip (%CHIP%)...
    esptool --chip %CHIP% --port %PORT% erase_flash
    if errorlevel 1 ( echo [ERROR] Erase failed & exit /b 1 )
    echo Flashing %FULL_BIN% ...
    esptool --chip %CHIP% --port %PORT% write-flash %BOOT_ADDR% "%FULL_BIN%"
) else if /i "%MODE%"=="fast" (
    echo Fast flashing %APP_BIN% ...
    esptool --chip %CHIP% --port %PORT% write-flash %APP_ADDR% "%APP_BIN%"
) else (
    echo Flashing %FULL_BIN% ...
    esptool --chip %CHIP% --port %PORT% write-flash %BOOT_ADDR% "%FULL_BIN%"
)

if errorlevel 1 (
    echo [ERROR] Flashing failed.
    echo         Make sure esptool is in PATH: run install_helpers.cmd
    exit /b 1
)
echo Done.
endlocal