@echo off
REM ========================================
REM LUMO V3 - QUICK AUTOMATED BUILD
REM ========================================

echo.
echo ========================================
echo    LUMO V3 - AUTOMATED BUILD
echo ========================================
echo.

REM Check Flutter
flutter --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Flutter not found!
    pause
    exit /b 1
)

REM Clean
echo 🧹 Cleaning...
flutter clean >nul 2>&1

REM Dependencies
echo 📦 Getting dependencies...
flutter pub get

REM Analyze
echo 🛠️ Analyzing code...
flutter analyze --no-fatal-infos

REM Build
echo 🚀 Building APK...
flutter build apk --release

if errorlevel 1 (
    echo.
    echo ❌ BUILD FAILED!
    pause
    exit /b 1
)

REM Copy to Desktop
echo 📂 Copying to Desktop...
for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set datetime=%%I
set TIMESTAMP=%datetime:~0,8%_%datetime:~8,6%
copy build\app\outputs\flutter-apk\app-release.apk "%USERPROFILE%\Desktop\Lumo_V3_%TIMESTAMP%.apk" >nul

echo.
echo ========================================
echo    ✅ BUILD SUCCESSFUL!
echo ========================================
echo.
echo 📦 APK: build\app\outputs\flutter-apk\app-release.apk
echo 📂 Desktop: Lumo_V3_%TIMESTAMP%.apk
echo.

pause
exit /b 0
