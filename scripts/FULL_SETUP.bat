@echo off
REM ============================================
REM LUMO - Full Setup Script (Windows)
REM Tek tikla tum sistemi kurar
REM ============================================

echo.
echo ========================================
echo   LUMO - FULL SETUP
echo   100M Users Free Infrastructure
echo ========================================
echo.

REM Check Node.js
where node >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Node.js is not installed!
    echo Please install from: https://nodejs.org
    pause
    exit /b 1
)
echo [OK] Node.js found

REM Check Flutter
where flutter >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Flutter is not installed!
    echo Please install from: https://flutter.dev
    pause
    exit /b 1
)
echo [OK] Flutter found

echo.
echo ========================================
echo   STEP 1: Install Dependencies
echo ========================================
echo.

cd /d "%~dp0.."

echo Installing Flutter dependencies...
call flutter pub get

echo.
echo Installing Node.js dependencies for scripts...
cd scripts
call npm init -y 2>nul
call npm install node-appwrite dotenv
cd ..

echo.
echo ========================================
echo   STEP 2: Environment Setup
echo ========================================
echo.

if not exist ".env" (
    echo Creating .env file from template...
    copy .env.example .env
    echo.
    echo [IMPORTANT] Please edit .env file with your credentials:
    echo - APPWRITE_ENDPOINT
    echo - APPWRITE_PROJECT_ID
    echo - APPWRITE_API_KEY
    echo - GROQ_API_KEY
    echo.
    notepad .env
    pause
)

echo [OK] .env file exists

echo.
echo ========================================
echo   STEP 3: Appwrite Database Setup
echo ========================================
echo.

echo Do you want to setup Appwrite database? (Y/N)
set /p SETUP_DB=
if /i "%SETUP_DB%"=="Y" (
    echo Running database setup...
    cd scripts
    node setup_appwrite_database.js
    cd ..
)

echo.
echo ========================================
echo   STEP 4: Signaling Server
echo ========================================
echo.

echo Do you want to deploy signaling server to Railway? (Y/N)
set /p DEPLOY_SERVER=
if /i "%DEPLOY_SERVER%"=="Y" (
    call scripts\deploy_signaling_server.bat
)

echo.
echo ========================================
echo   STEP 5: Build APK
echo ========================================
echo.

echo Do you want to build release APK? (Y/N)
set /p BUILD_APK=
if /i "%BUILD_APK%"=="Y" (
    echo Building release APK...
    call flutter build apk --release
    echo.
    echo APK location: build\app\outputs\flutter-apk\app-release.apk
)

echo.
echo ========================================
echo   SETUP COMPLETE!
echo ========================================
echo.
echo Summary:
echo - Flutter dependencies: OK
echo - Environment: OK
echo - Database: %SETUP_DB%
echo - Signaling Server: %DEPLOY_SERVER%
echo - APK Build: %BUILD_APK%
echo.
echo Next Steps:
echo 1. Test the app: flutter run
echo 2. Deploy to stores
echo 3. Enjoy 100M users for FREE!
echo.
echo Documentation:
echo - 100M_USERS_FREE_PLAN.md
echo - ORACLE_CLOUD_FREE_SETUP.md
echo - APPWRITE_DATABASE_SCHEMA.md
echo.
pause
