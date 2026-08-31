@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Lily Xiaozhi - Build APK
color 0B

echo ========================================================
echo              LILY XIAOZHI - BUILD APK
echo ========================================================
echo.
where flutter >nul 2>nul
if %errorlevel%==0 goto :check_android

echo Flutter chua co tren may. Script se tai Flutter stable tu Google.
set "FLUTTER_DIR=%USERPROFILE%\lily_flutter_sdk"
set "FLUTTER_ZIP=%TEMP%\flutter_windows_stable.zip"
if exist "%FLUTTER_DIR%\flutter\bin\flutter.bat" goto :use_local

echo Dang tai Flutter stable...
powershell -NoProfile -ExecutionPolicy Bypass -File "%CD%\tools\get_flutter.ps1"
if errorlevel 1 goto :fail
:use_local
set "PATH=%FLUTTER_DIR%\flutter\bin;%PATH%"

:check_android
echo.
echo Kiem tra Android toolchain...
for /f "delims=" %%i in ('flutter doctor --machine 2^>nul') do set DOCTOR_OK=1
flutter doctor

echo.
echo [1/5] Tao/bo sung bo Android build day du...
call flutter create . --platforms=android --org com.lily --project-name lily_xiaozhi
if errorlevel 1 goto :fail

rem Restore Lily Android settings after flutter create.
copy /Y "tools\android_overlay\app\src\main\AndroidManifest.xml" "android\app\src\main\AndroidManifest.xml" >nul
copy /Y "tools\android_overlay\app\build.gradle.kts" "android\app\build.gradle.kts" >nul

echo [2/5] Cai dependencies...
call flutter pub get
if errorlevel 1 goto :fail

echo [3/5] Kiem tra source...
call flutter analyze
if errorlevel 1 echo Canh bao: flutter analyze co thong bao, van thu build.

echo [4/5] Build APK release...
call flutter build apk --release
if errorlevel 1 goto :android_help

echo [5/5] Sao chep APK ra thu muc project...
copy /Y "build\app\outputs\flutter-apk\app-release.apk" "Lily_Xiaozhi_v0.2.1.apk" >nul

echo.
echo ========================================================
echo BUILD THANH CONG
echo File: %CD%\Lily_Xiaozhi_v0.2.1.apk
echo ========================================================
start "" "%CD%"
pause
exit /b 0

:android_help
echo.
echo Android toolchain chua san sang hoac build gap loi.
echo Neu may chua co Android Studio, cai Android Studio mot lan de co Android SDK.
echo Sau do mo Android Studio ^> SDK Manager va cai Android SDK Platform + Build Tools.
echo Chay lai file nay. Neu van loi, gui anh cua so loi cho ChatGPT.
goto :fail

:fail
echo.
echo ========================================================
echo BUILD CHUA THANH CONG.
echo Khong can tu sua code; gui anh loi cho ChatGPT de tiep tuc xu ly.
echo ========================================================
pause
exit /b 1
