@echo off
setlocal enabledelayedexpansion

REM ====== SETTINGS ======
set "CLI_DIR=%~dp0"
set "CLI_DIR=%CLI_DIR:~0,-1%"
set "ESP32_TOOLS=%CLI_DIR%\packages\packages\esp32\tools"
REM ======================

echo === install_helpers: ESP32-C3 CLI helpers ===
echo Helper directory: %CLI_DIR%
echo.

REM 1. Sanity check: helpers must live next to arduino-cli.exe
if not exist "%CLI_DIR%\arduino-cli.exe" (
    echo [ERROR] arduino-cli.exe not found in %CLI_DIR%
    echo         Put all helper scripts into the arduino_cli directory.
    exit /b 1
)
if not exist "%CLI_DIR%\cli.cmd" (
    echo [ERROR] cli.cmd not found in %CLI_DIR%
    exit /b 1
)
if not exist "%CLI_DIR%\config.yaml" (
    echo [ERROR] config.yaml not found in %CLI_DIR%
    exit /b 1
)
echo [OK] arduino-cli.exe, cli.cmd, config.yaml found.

REM 2. Ensure the helper directory itself is in user PATH
call "%CLI_DIR%\add2path.cmd" check "%CLI_DIR%"
call "%CLI_DIR%\add2path.cmd" add "%CLI_DIR%"
echo.

REM 3. Locate esptool.exe inside the ESP32 package
set "ESPTOOL_DIR="
if exist "%ESP32_TOOLS%\esptool_py" (
    for /d %%D in ("%ESP32_TOOLS%\esptool_py\*") do (
        if exist "%%D\esptool.exe" set "ESPTOOL_DIR=%%D"
    )
)

if not defined ESPTOOL_DIR (
    echo [ERROR] esptool.exe not found under:
    echo         %ESP32_TOOLS%\esptool_py
    echo         Install the ESP32 core first:
    echo         cli.cmd core install esp32:esp32
    exit /b 1
)
echo [OK] esptool found: %ESPTOOL_DIR%\esptool.exe

REM 4. Ensure esptool directory is in user PATH
call "%CLI_DIR%\add2path.cmd" check "%ESPTOOL_DIR%"
call "%CLI_DIR%\add2path.cmd" add "%ESPTOOL_DIR%"
echo.

REM 5. Final notes
echo === Done ===
echo If PATH was modified, open a NEW CMD window before using
echo compc3.cmd / uplc3.cmd / serial.cmd.
echo.
echo Helper directory in PATH: %CLI_DIR%
echo esptool directory in PATH: %ESPTOOL_DIR%
endlocal