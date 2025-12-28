#!/bin/bash
# ============================================
# LUMO Signaling Server - Auto Deploy Script
# Deploy to Railway (FREE - 500 hours/month)
# ============================================

echo "🚀 LUMO Signaling Server Deployment"
echo "===================================="
echo ""

# Check if Railway CLI is installed
if ! command -v railway &> /dev/null; then
    echo "📦 Installing Railway CLI..."
    npm install -g @railway/cli
fi

# Navigate to signaling server directory
cd "$(dirname "$0")/../signaling_server" || exit

echo "📁 Current directory: $(pwd)"
echo ""

# Check if package.json exists
if [ ! -f "package.json" ]; then
    echo "❌ Error: package.json not found!"
    echo "   Make sure you're in the correct directory."
    exit 1
fi

echo "✅ package.json found"
echo ""

# Login to Railway
echo "🔐 Logging into Railway..."
echo "   (This will open a browser window)"
railway login

# Initialize Railway project
echo ""
echo "🏗️ Initializing Railway project..."
railway init

# Deploy
echo ""
echo "🚀 Deploying to Railway..."
railway up

# Get deployment URL
echo ""
echo "🌐 Getting deployment URL..."
railway domain

echo ""
echo "============================================"
echo "✅ DEPLOYMENT COMPLETE!"
echo "============================================"
echo ""
echo "📝 Next Steps:"
echo "1. Copy the URL above (e.g., https://your-app.up.railway.app)"
echo "2. Open: lib/core/services/signaling_service.dart"
echo "3. Replace 'wss://your-signaling-server.com' with your URL"
echo "4. Test: curl https://your-app.up.railway.app/health"
echo ""
echo "🎉 Your signaling server is now live!"
