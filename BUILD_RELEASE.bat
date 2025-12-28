@echo off
echo =====================================================
echo    LUMO - PLAY STORE RELEASE BUILD
echo =====================================================
echo.

:: Check if keystore exists
if not exist "android\app\keystore\lumo-release.jks" (
    echo [ERROR] Keystore not found!
    echo Please run: keytool -genkey -v -keystore android/app/keystore/lumo-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias lumo
    pause
    exit /b 1
)

:: Check if .env exists
if not exist ".env" (
    echo [WARNING] .env file not found!
    echo Copying from .env.production...
    copy .env.production .env
)

echo [1/4] Cleaning previous builds...
call flutter clean

echo [2/4] Getting dependencies...
call flutter pub get

echo [3/4] Running analysis...
call flutter analyze --no-fatal-warnings --no-fatal-infos

echo [4/4] Building Release APK...
call flutter build apk --release

echo.
echo =====================================================
echo    BUILD COMPLETE!
echo =====================================================
echo.
echo APK Location: build\app\outputs\flutter-apk\app-release.apk
echo.
echo Next Steps:
echo 1. Test the APK on a real device
echo 2. Upload to Google Play Console
echo 3. Fill out the store listing
echo 4. Submit for review
echo.
pause
