@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

set "FLUTTER="
where flutter >nul 2>nul && set "FLUTTER=flutter"
if not defined FLUTTER if exist "%LOCALAPPDATA%\flutter\bin\flutter.bat" set "FLUTTER=%LOCALAPPDATA%\flutter\bin\flutter.bat"
if not defined FLUTTER if exist "%USERPROFILE%\development\flutter\bin\flutter.bat" set "FLUTTER=%USERPROFILE%\development\flutter\bin\flutter.bat"
if not defined FLUTTER if exist "%USERPROFILE%\flutter\bin\flutter.bat" set "FLUTTER=%USERPROFILE%\flutter\bin\flutter.bat"
if not defined FLUTTER if exist "C:\flutter\bin\flutter.bat" set "FLUTTER=C:\flutter\bin\flutter.bat"

if not defined FLUTTER (
  echo.
  echo [X] Flutter not found. Install Flutter and add it to PATH:
  echo     https://docs.flutter.dev/get-started/install/windows
  echo.
  pause
  exit /b 1
)

if "%~1"=="" goto menu
if /I "%~1"=="windows" goto run_windows
if /I "%~1"=="android" goto run_android
if /I "%~1"=="web" goto run_web
if /I "%~1"=="apk" goto build_apk
if /I "%~1"=="list" goto list_devices
echo Usage: run_app.bat [windows^|android^|web^|apk^|list]
exit /b 1

:menu
echo ==============================================
echo    My CIC - Canadian Institute Egypt
echo ==============================================
echo 1^) Run on Windows Desktop
echo 2^) Run on Android ^(device/emulator^)
echo 3^) Run on Web ^(Chrome/Edge^)
echo 4^) Build Android APK ^(release^)
echo 5^) Build Windows app ^(release^)
echo 6^) List available devices
echo 7^) Exit
echo ----------------------------------------------
set /p "choice=Choose 1-7: "
if "%choice%"=="1" goto run_windows
if "%choice%"=="2" goto run_android
if "%choice%"=="3" goto run_web
if "%choice%"=="4" goto build_apk
if "%choice%"=="5" goto build_windows
if "%choice%"=="6" goto list_devices
exit /b 0

:prepare
echo.
echo ^> Flutter: %FLUTTER%
call "%FLUTTER%" --version
echo ^> Updating packages...
call "%FLUTTER%" pub get
if errorlevel 1 (pause & exit /b 1)
exit /b 0

:run_windows
call :prepare
echo ^> Running on Windows...
call "%FLUTTER%" run -d windows
goto end

:run_android
call :prepare
echo ^> Available devices:
call "%FLUTTER%" devices
echo ^> Running on Android...
call "%FLUTTER%" run -d android
goto end

:run_web
call :prepare
echo ^> Running on Web...
call "%FLUTTER%" run -d chrome
goto end

:build_apk
call :prepare
echo ^> Building Android APK...
call "%FLUTTER%" build apk --release
if errorlevel 1 (echo Build failed & goto end)
echo.
echo [OK] APK: build\app\outputs\flutter-apk\app-release.apk
if not exist "releases\android" mkdir "releases\android"
copy /Y "build\app\outputs\flutter-apk\app-release.apk" "releases\android\MyCIC-release.apk" >nul
echo [OK] Copied to: releases\android\MyCIC-release.apk
goto end

:build_windows
call :prepare
echo ^> Building Windows app...
call "%FLUTTER%" build windows --release
if errorlevel 1 (echo Build failed & goto end)
echo.
echo [OK] Output: build\windows\x64\runner\Release\
goto end

:list_devices
call "%FLUTTER%" devices
goto end

:end
echo.
pause
exit /b 0
