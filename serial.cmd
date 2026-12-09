@echo off
if "%~1"=="" (
    set "PORT=COM3"
) else (
    set "PORT=%~1"
)
call cli.cmd monitor -p %PORT% --config baudrate=115200