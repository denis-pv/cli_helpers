@echo off
set "CHIP=esp8266"
set "BUILD_DIR=build_8266"
set "BOOT_ADDR=0x0"
set "APP_ADDR=0x0"
set "DEFAULT_PORT=COM3"
call "%~dp0upl.cmd" %*