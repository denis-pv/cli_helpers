@echo off
set "CHIP=esp32"
set "BUILD_DIR=build_32"
set "BOOT_ADDR=0x1000"
set "APP_ADDR=0x10000"
set "DEFAULT_PORT=COM3"
call "%~dp0upl.cmd" %*