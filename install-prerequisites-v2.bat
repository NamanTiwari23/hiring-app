@echo off
echo ========================================
echo   JDK 17 and Maven Installation Script
echo   (Improved Version with Fallback URLs)
echo ========================================
echo.
echo This script will install JDK 17 and Maven automatically.
echo It includes multiple download URLs for better reliability.
echo You need to run this as Administrator.
echo.
pause

powershell -ExecutionPolicy Bypass -File "%~dp0install-prerequisites-v2.ps1"

echo.
echo Installation completed!
echo Please restart your command prompt/PowerShell to use the new tools.
pause

