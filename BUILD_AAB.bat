@echo off
echo =====================================================
echo    LUMO - PLAY STORE AAB BUILD
echo =====================================================
echo.
echo AAB (Android App Bundle) is required for Play Store
echo.

:: Check if keystore exists
if not exist "android\app\keystore\lumo-release.jks" (
    echo [ERROR] Keystore not found!
    pause
    exit /b 1
)

echo [1/4] Cleaning previous builds...
call flutter clean

echo [2/4] Getting dependencies...
call flutter pub get

echo [3/4] Running analysis...
call flutter analyze --no-fatal-warnings --no-fatal-infos

echo [4/4] Building Release AAB...
call flutter build appbundle --release

echo.
echo =====================================================
echo    BUILD COMPLETE!
echo =====================================================
echo.
echo AAB Location: build\app\outputs\bundle\release\app-release.aab
echo.
echo Upload this AAB file to Google Play Console
echo.
pause
