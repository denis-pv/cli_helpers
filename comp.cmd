@echo off
setlocal enabledelayedexpansion

REM Universal compile script.
REM Expects the following variables to be set by the wrapper:
REM   FQBN, CHIP, BUILD_DIR, BOOT_ADDR, PART_ADDR, APP_ADDR, HAS_PARTITIONS

if not defined FQBN          ( echo [ERROR] FQBN is not set & exit /b 1 )
if not defined CHIP          ( echo [ERROR] CHIP is not set & exit /b 1 )
if not defined BUILD_DIR     ( echo [ERROR] BUILD_DIR is not set & exit /b 1 )
if not defined BOOT_ADDR     ( echo [ERROR] BOOT_ADDR is not set & exit /b 1 )
if not defined APP_ADDR      ( echo [ERROR] APP_ADDR is not set & exit /b 1 )
if not defined HAS_PARTITIONS set "HAS_PARTITIONS=1"
if "%HAS_PARTITIONS%"=="1" if not defined PART_ADDR (
    echo [ERROR] PART_ADDR is not set
    exit /b 1
)

echo Build dir: %BUILD_DIR%
echo FQBN:      %FQBN%

REM 1. Find .ino prefix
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
echo Project:   %INO_FILE%

REM 2. Compile
echo Compiling...
call cli.cmd compile --fqbn "%FQBN%" --output-dir "%BUILD_DIR%" .
if errorlevel 1 (
    echo [ERROR] Compilation failed.
    exit /b 1
)

set "BOOT_BIN=%BUILD_DIR%\%INO_FILE%.ino.bootloader.bin"
set "PART_BIN=%BUILD_DIR%\%INO_FILE%.ino.partitions.bin"
set "APP_BIN=%BUILD_DIR%\%INO_FILE%.ino.bin"
set "FULL_BIN=%BUILD_DIR%\%INO_FILE%_full.bin"

if not exist "%BOOT_BIN%" ( echo [ERROR] Missing %BOOT_BIN% & exit /b 1 )
if not exist "%APP_BIN%"  ( echo [ERROR] Missing %APP_BIN% & exit /b 1 )
if "%HAS_PARTITIONS%"=="1" if not exist "%PART_BIN%" (
    echo [ERROR] Missing %PART_BIN%
    exit /b 1
)

REM 3. Merge
echo Merging into %FULL_BIN% ...
if "%HAS_PARTITIONS%"=="1" (
    esptool --chip %CHIP% merge-bin -o "%FULL_BIN%" ^
        %BOOT_ADDR% "%BOOT_BIN%" ^
        %PART_ADDR% "%PART_BIN%" ^
        %APP_ADDR% "%APP_BIN%"
) else (
    esptool --chip %CHIP% merge-bin -o "%FULL_BIN%" ^
        %BOOT_ADDR% "%BOOT_BIN%" ^
        %APP_ADDR% "%APP_BIN%"
)

if errorlevel 1 (
    echo [ERROR] Merge failed.
    echo         Make sure esptool is in PATH: run install_helpers.cmd
    exit /b 1
)
echo Done: %FULL_BIN%
endlocal