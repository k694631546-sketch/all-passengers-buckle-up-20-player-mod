@echo off
chcp 65001 >nul
title TJ20Plus Installer
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" %*
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" echo Installer exited with code %RC%.
pause
exit /b %RC%
