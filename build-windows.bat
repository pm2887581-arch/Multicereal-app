@echo off
REM Build script for Windows installer
REM Usage: build-windows.bat

echo Building PWA...
call npm run build
if %errorlevel% neq 0 exit /b %errorlevel%

echo Installing Electron dependencies...
cd electron
call npm install
if %errorlevel% neq 0 exit /b %errorlevel%

echo Building Windows installer...
call npm run electron-build-win
if %errorlevel% neq 0 exit /b %errorlevel%

echo.
echo Build complete! Installers in: electron\dist\
dir dist\

cd ..
