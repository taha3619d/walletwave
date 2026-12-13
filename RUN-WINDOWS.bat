@echo off
cd /d "%~dp0"
set "FLUTTER_CMD="
where flutter >nul 2>nul
if %errorlevel%==0 set "FLUTTER_CMD=flutter"
if not defined FLUTTER_CMD if exist "C:\flutter\bin\flutter.bat" set "FLUTTER_CMD=C:\flutter\bin\flutter.bat"
if not defined FLUTTER_CMD (
  echo Flutter SDK was not found at C:\flutter.
  echo Install Flutter there or add its bin folder to PATH, then run this file again.
  pause
  exit /b 1
)
echo Using %FLUTTER_CMD%
call "%FLUTTER_CMD%" --version
call "%FLUTTER_CMD%" pub get
if errorlevel 1 (
  echo flutter pub get failed. Screenshot this window and send it.
  pause
  exit /b 1
)
call "%FLUTTER_CMD%" run -d chrome
pause
