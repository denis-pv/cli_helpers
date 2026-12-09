@echo off
setlocal

REM add2path.cmd — manage user PATH via PowerShell
REM Usage:
REM   add2path add "C:\MyTools\bin"
REM   add2path remove "C:\MyTools\bin"
REM   add2path check "C:\MyTools\bin"
REM   add2path list

if "%~1"=="" goto usage
if "%~2"=="" if /I not "%~1"=="list" goto usage

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$action='%~1'; $path='%~2';" ^
  "$target=$path.TrimEnd('\');" ^
  "$cur=[Environment]::GetEnvironmentVariable('PATH','User');" ^
  "$list=@($cur -split ';' | Where-Object {$_ -ne ''});" ^
  "$exists=@($list | Where-Object {$_.TrimEnd('\') -ieq $target}).Count -gt 0;" ^
  "switch($action.ToLower()){" ^
  "  'add'{ if($exists){Write-Host 'Already present:' $path -ForegroundColor Yellow}" ^
  "         else{ $new=($list+$path) -join ';'; [Environment]::SetEnvironmentVariable('PATH',$new,'User'); Write-Host 'Added:' $path -ForegroundColor Green; Write-Host 'Open a new CMD window for changes to take effect.' -ForegroundColor Cyan } }" ^
  "  'remove'{ if(-not $exists){Write-Host 'No such path:' $path -ForegroundColor Yellow}" ^
  "            else{ $new=(@($list | Where-Object {$_.TrimEnd('\') -ine $target})) -join ';'; [Environment]::SetEnvironmentVariable('PATH',$new,'User'); Write-Host 'Removed:' $path -ForegroundColor Green; Write-Host 'Open a new CMD window for changes to take effect.' -ForegroundColor Cyan } }" ^
  "  'check'{ if($exists){Write-Host 'Present in PATH:' $path -ForegroundColor Green}else{Write-Host 'Not in PATH:' $path -ForegroundColor Yellow} }" ^
  "  'list'{ $list | ForEach-Object { Write-Host $_ } }" ^
  "  default{ Write-Host 'Unknown action:' $action -ForegroundColor Red; exit 1 } }"
exit /b %errorlevel%

:usage
echo Usage:
echo   %~nx0 add    "C:\MyTools\bin"
echo   %~nx0 remove "C:\MyTools\bin"
echo   %~nx0 check  "C:\MyTools\bin"
echo   %~nx0 list
exit /b 1