@echo off
set "CHIP=esp32s3"
set "BUILD_DIR=build_S3"
set "BOOT_ADDR=0x0"
set "APP_ADDR=0x10000"
set "DEFAULT_PORT=COM3"


if "%~1"=="" (
set "DEFAULT_PORT=COM3"

) else (
set "DEFAULT_PORT=%~1"

)

call "%~dp0upl.cmd" %*