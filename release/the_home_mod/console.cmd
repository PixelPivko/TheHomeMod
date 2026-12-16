@echo off
rem The Home Mod console. Started by loader.gd, shows console.tmp until the game closes.
setlocal DisableDelayedExpansion
%SystemRoot%\System32\chcp.com 65001 >nul
title The Home Mod
pushd "%~dp0"
set /a shown=0

:loop
set "alive="
for /f %%p in ('%SystemRoot%\System32\tasklist.exe /nh /fi "PID eq %THM_PID%" ^| %SystemRoot%\System32\find.exe "%THM_PID%"') do set "alive=1"
set "skip="
if %shown% gtr 0 set "skip=skip=%shown% "
for /f "%skip%tokens=1* delims=:" %%a in ('%SystemRoot%\System32\findstr.exe /n "^" console.tmp') do (
	echo(%%b
	set /a shown=%%a
)
if not defined alive goto end
%SystemRoot%\System32\timeout.exe /t 1 /nobreak >nul
goto loop

:end
echo(
echo(%THM_BYE%
%SystemRoot%\System32\timeout.exe /t 5 >nul
