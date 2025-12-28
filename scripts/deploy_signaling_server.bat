@echo off
REM ============================================
REM LUMO Signaling Server - Windows Deploy Script
REM Deploy to Railway (FREE - 500 hours/month)
REM ============================================

echo.
echo ========================================
echo   LUMO Signaling Server Deployment
echo ========================================
echo.

REM Check if Node.js is installed
where node >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Node.js is not installed!
    echo Please install Node.js from: https://nodejs.org
    pause
    exit /b 1
)

echo [OK] Node.js found

REM Check if Railway CLI is installed
where railway >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [INFO] Installing Railway CLI...
    npm install -g @railway/cli
)

echo [OK] Railway CLI ready

REM Navigate to signaling server directory
cd /d "%~dp0..\signaling_server"

echo.
echo [INFO] Current directory: %CD%
echo.

REM Check if package.json exists
if not exist "package.json" (
    echo [ERROR] package.json not found!
    echo Make sure you're in the correct directory.
    pause
    exit /b 1
)

echo [OK] package.json found
echo.

REM Login to Railway
echo [STEP 1] Logging into Railway...
echo (This will open a browser window)
echo.
railway login

REM Initialize Railway project
echo.
echo [STEP 2] Initializing Railway project...
railway init

REM Deploy
echo.
echo [STEP 3] Deploying to Railway...
railway up

REM Get deployment URL
echo.
echo [STEP 4] Getting deployment URL...
railway domain

echo.
echo ========================================
echo   DEPLOYMENT COMPLETE!
echo ========================================
echo.
echo Next Steps:
echo 1. Copy the URL above (e.g., https://your-app.up.railway.app)
echo 2. Open: lib\core\services\signaling_service.dart
echo 3. Replace 'wss://your-signaling-server.com' with your URL
echo 4. Test: curl https://your-app.up.railway.app/health
echo.
echo Your signaling server is now live!
echo.
pause
