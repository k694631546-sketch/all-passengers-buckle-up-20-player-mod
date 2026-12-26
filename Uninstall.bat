@echo off
chcp 65001 >nul
title TJ20Plus Uninstaller
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Uninstall.ps1" %*
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" echo Uninstaller exited with code %RC%.
pause
exit /b %RC%
