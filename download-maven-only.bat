@echo off
echo ========================================
echo   Maven Installation Script
echo ========================================
echo.
echo This script will download and install Maven only.
echo You need to run this as Administrator.
echo.
pause

powershell -ExecutionPolicy Bypass -File "%~dp0download-maven-only.ps1"

echo.
echo Maven installation completed!
echo Please restart your command prompt/PowerShell to use Maven.
pause

