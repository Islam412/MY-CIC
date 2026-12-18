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
  echo [X] Flutter not found. Install Flutter and add it to PATH.
  pause
  exit /b 1
)

set "TARGET=%~1"
if "%TARGET%"=="" set "TARGET=all"

call "%FLUTTER%" pub get
if errorlevel 1 (pause & exit /b 1)

if /I "%TARGET%"=="android" goto android
if /I "%TARGET%"=="windows" goto windows
if /I "%TARGET%"=="all" goto all
echo Usage: build_app.bat [android^|windows^|all]
pause
exit /b 1

:android
call "%FLUTTER%" build apk --release
if errorlevel 1 goto fail
if not exist "releases\android" mkdir "releases\android"
copy /Y "build\app\outputs\flutter-apk\app-release.apk" "releases\android\MyCIC-release.apk" >nul
echo [OK] releases\android\MyCIC-release.apk
goto done

:windows
call "%FLUTTER%" build windows --release
if errorlevel 1 goto fail
echo [OK] build\windows\x64\runner\Release\
goto done

:all
call "%FLUTTER%" build apk --release
if not errorlevel 1 (
  if not exist "releases\android" mkdir "releases\android"
  copy /Y "build\app\outputs\flutter-apk\app-release.apk" "releases\android\MyCIC-release.apk" >nul
  echo [OK] releases\android\MyCIC-release.apk
)
call "%FLUTTER%" build windows --release
if not errorlevel 1 echo [OK] build\windows\x64\runner\Release\
goto done

:fail
echo [X] Build failed.
:done
echo.
pause
exit /b 0
