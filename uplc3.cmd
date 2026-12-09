@echo off
set "CHIP=esp32c3"
set "BUILD_DIR=build_C3"
set "BOOT_ADDR=0x0"
set "APP_ADDR=0x10000"
set "DEFAULT_PORT=COM3"
call "%~dp0upl.cmd" %*