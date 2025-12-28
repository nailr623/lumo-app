# 📹 LUMO Video Chat - Complete Setup Guide

**Status:** ✅ Ready to Deploy  
**Last Updated:** December 27, 2025

---

## 🎯 Overview

LUMO video chat uses WebRTC for peer-to-peer video calls with a WebSocket signaling server for connection establishment.

### Architecture

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│  User A     │ ◄─────► │   Signaling  │ ◄─────► │  User B     │
│  (Mobile)   │         │    Server    │         │  (Mobile)   │
└─────────────┘         └──────────────┘         └─────────────┘
       │                                                 │
       └─────────────────────────────────────────────────┘
                    P2P Video/Audio Stream
                    (via STUN/TURN servers)
```

---

## 📦 What's Included

### Flutter App (Client)
- ✅ `WebRTCManager` - Main WebRTC handler
- ✅ `SignalingService` - WebSocket communication
- ✅ `VideoChatScreen` - UI for video calls
- ✅ STUN server configuration (Google's free servers)
- ✅ Error handling & reconnection logic

### Signaling Server (Node.js)
- ✅ WebSocket server for signaling
- ✅ User registration & routing
- ✅ Health check endpoint
- ✅ Production-ready deployment configs

---

## 🚀 Quick Start

### Step 1: Deploy Signaling Server

#### Option A: Railway (Recommended - Easiest)

1. Go to https://railway.app
2. Click "New Project"
3. Select "Deploy from GitHub repo"
4. Connect your repo
5. Select `signaling_server` folder
6. Railway auto-detects Node.js and deploys
7. Copy your WebSocket URL (e.g., `wss://lumo-signaling.up.railway.app`)

**Cost:** Free tier (500 hours/month), then $5/month

#### Option B: Render

1. Go to https://render.com
2. Click "New +" → "Web Service"
3. Connect GitHub repo
4. Root Directory: `signaling_server`
5. Build Command: `npm install`
6. Start Command: `npm start`
7. Deploy!

**Cost:** Free tier (750 hours/month), then $7/month

#### Option C: Heroku

```bash
cd signaling_server
heroku create lumo-signaling
git init
git add .
git commit -m "Deploy signaling server"
git push heroku main
```

**Cost:** Free tier with credit card, then $7/month

#### Option D: Local Testing

```bash
cd signaling_server
npm install
npm start
```

Server runs on `http://localhost:8080`

---

### Step 2: Configure Flutter App

Update `lib/core/services/signaling_service.dart`:

```dart
String _getSignalingServerUrl() {
  if (kDebugMode) {
    // Local development
    return 'ws://localhost:8080';
  } else {
    // Production - REPLACE WITH YOUR SERVER URL
    return 'wss://your-signaling-server.railway.app';
  }
}
```

**Replace** `your-signaling-server.railway.app` with your actual server URL.

---

### Step 3: Add TURN Server (Optional but Recommended)

STUN servers work for most connections, but TURN servers are needed when users are behind strict NATs/firewalls.

#### Free TURN Server (Metered.ca)

Update `lib/core/services/webrtc_manager.dart`:

```dart
final Map<String, dynamic> _iceServers = {
  'iceServers': [
    // STUN servers (free)
    {'urls': 'stun:stun.l.google.com:19302'},
    
    // TURN servers (free tier available)
    {
      'urls': 'turn:openrelay.metered.ca:80',
      'username': 'openrelayproject',
      'credential': 'openrelayproject',
    },
    {
      'urls': 'turn:openrelay.metered.ca:443',
      'username': 'openrelayproject',
      'credential': 'openrelayproject',
    },
  ],
};
```

**Note:** Free TURN servers have usage limits. For production, consider:
- **Twilio TURN**: https://www.twilio.com/stun-turn
- **Metered.ca**: https://www.metered.ca/tools/openrelay/
- **Xirsys**: https://xirsys.com/

---

### Step 4: Test the Setup

#### Test Signaling Server

```bash
# Health check
curl https://your-server.railway.app/health

# Expected response:
# {"status":"ok","clients":0}
```

#### Test WebSocket Connection

```bash
# Install wscat
npm install -g wscat

# Connect
wscat -c wss://your-server.railway.app

# Send register message
{"type":"register","userId":"test123"}

# You should see: {"type":"registered","userId":"test123"}
```

#### Test in Flutter App

1. Run app on two devices/emulators
2. Login with different accounts
3. Navigate to Video Chat
4. Start a call
5. Accept on other device
6. Video should connect!

---

## 🔧 Configuration Options

### Media Constraints

Adjust video quality in `webrtc_manager.dart`:

```dart
final Map<String, dynamic> _mediaConstraints = {
  'audio': true,
  'video': {
    'facingMode': 'user',
    'width': {'ideal': 1280, 'max': 1920},  // Lower for slower connections
    'height': {'ideal': 720, 'max': 1080},
    'frameRate': {'ideal': 30, 'max': 60},  // Lower for slower connections
  },
};
```

**Recommendations:**
- **Low bandwidth:** 640x480 @ 15fps
- **Medium bandwidth:** 1280x720 @ 30fps
- **High bandwidth:** 1920x1080 @ 60fps

### ICE Servers

Add more STUN/TURN servers for better connectivity:

```dart
final Map<String, dynamic> _iceServers = {
  'iceServers': [
    {'urls': 'stun:stun.l.google.com:19302'},
    {'urls': 'stun:stun1.l.google.com:19302'},
    {'urls': 'stun:stun2.l.google.com:19302'},
    {'urls': 'stun:stun3.l.google.com:19302'},
    {'urls': 'stun:stun4.l.google.com:19302'},
    // Add TURN servers here
  ],
};
```

---

## 📊 Usage in App

### Initialize WebRTC

```dart
final webrtc = WebRTCManager();
await webrtc.initialize(currentUserId);
```

### Start a Call

```dart
await webrtc.startCall(targetUserId);
```

### Answer a Call

```dart
await webrtc.answerCall(callerId);
```

### End a Call

```dart
await webrtc.endCall();
```

### Listen to Streams

```dart
// Local video stream
webrtc.localStream.listen((stream) {
  localRenderer.srcObject = stream;
});

// Remote video stream
webrtc.remoteStream.listen((stream) {
  remoteRenderer.srcObject = stream;
});

// Call state
webrtc.callState.listen((state) {
  print('Call state: $state');
});
```

### Controls

```dart
// Toggle microphone
webrtc.toggleMicrophone();

// Toggle camera
webrtc.toggleCamera();

// Switch camera (front/back)
await webrtc.switchCamera();
```

---

## 🐛 Troubleshooting

### Issue: "Cannot connect to signaling server"

**Solutions:**
1. Check if server is running: `curl https://your-server.com/health`
2. Verify WebSocket URL in `signaling_service.dart`
3. Check firewall/network settings
4. Ensure using `wss://` (not `ws://`) for production

### Issue: "Video not showing"

**Solutions:**
1. Check camera permissions in `AndroidManifest.xml` and `Info.plist`
2. Verify media constraints are correct
3. Check if local stream is acquired: `webrtc.localStream`
4. Test on real device (emulators may have camera issues)

### Issue: "Connection fails after a few seconds"

**Solutions:**
1. Add TURN server (STUN alone may not work behind NAT)
2. Check ICE candidate exchange in logs
3. Verify peer connection state
4. Test network connectivity

### Issue: "Audio works but no video"

**Solutions:**
1. Check video track is enabled: `videoTrack.enabled`
2. Verify video constraints
3. Test camera separately
4. Check device compatibility

### Issue: "High latency/lag"

**Solutions:**
1. Lower video resolution/framerate
2. Use TURN server closer to users
3. Check network bandwidth
4. Optimize media constraints

---

## 🔐 Security Considerations

### For Production

1. **Add Authentication**
   ```javascript
   // In signaling server
   ws.on('message', (message) => {
     const data = JSON.parse(message);
     if (!verifyToken(data.token)) {
       ws.close(1008, 'Unauthorized');
       return;
     }
   });
   ```

2. **Enable SSL/TLS**
   - Use `wss://` instead of `ws://`
   - Get SSL certificate (Let's Encrypt is free)
   - Most hosting platforms provide SSL automatically

3. **Rate Limiting**
   ```javascript
   // Limit messages per user
   const rateLimit = new Map();
   // Check and enforce limits
   ```

4. **Input Validation**
   ```javascript
   // Validate all incoming messages
   if (!data.type || !data.from || !data.to) {
     return; // Invalid message
   }
   ```

---

## 💰 Cost Estimates

### Signaling Server
- **Railway**: Free (500 hrs/month), then $5/month
- **Render**: Free (750 hrs/month), then $7/month
- **Heroku**: Free with card, then $7/month
- **DigitalOcean**: $5/month (always-on)

### TURN Server (Optional)
- **Metered.ca**: Free tier (50 GB/month), then $29/month
- **Twilio**: Pay-as-you-go (~$0.0004/minute)
- **Xirsys**: $10/month (10 GB)
- **Self-hosted**: $5-10/month (DigitalOcean droplet)

### Total Monthly Cost
- **Minimum**: $0 (free tiers)
- **Recommended**: $5-15/month (signaling + TURN)
- **Production**: $20-50/month (dedicated servers)

---

## 📈 Scaling

### For 100 concurrent calls:
- **Signaling Server**: 1 instance ($5-10/month)
- **TURN Server**: 50 GB bandwidth (~$15/month)
- **Total**: ~$25/month

### For 1000 concurrent calls:
- **Signaling Server**: 2-3 instances ($15-30/month)
- **TURN Server**: 500 GB bandwidth (~$150/month)
- **Load Balancer**: $10/month
- **Total**: ~$200/month

---

## 🧪 Testing Checklist

- [ ] Signaling server deployed and accessible
- [ ] Health check endpoint working
- [ ] WebSocket connection successful
- [ ] User registration working
- [ ] Offer/Answer exchange working
- [ ] ICE candidates exchanged
- [ ] Video stream visible on both sides
- [ ] Audio working
- [ ] Camera toggle working
- [ ] Microphone toggle working
- [ ] Camera switch working (front/back)
- [ ] Call end working
- [ ] Reconnection after network loss
- [ ] Multiple simultaneous calls (if supported)

---

## 📚 Additional Resources

- [WebRTC Documentation](https://webrtc.org/)
- [flutter_webrtc Package](https://pub.dev/packages/flutter_webrtc)
- [WebSocket Protocol](https://developer.mozilla.org/en-US/docs/Web/API/WebSocket)
- [STUN/TURN Servers](https://www.twilio.com/docs/stun-turn)

---

## 🆘 Support

For issues or questions:
- Check logs: `railway logs` or `heroku logs --tail`
- Test WebSocket: `wscat -c wss://your-server.com`
- Debug Flutter: Enable verbose logging in `webrtc_manager.dart`
- Create GitHub issue with logs

---

## ✅ Deployment Checklist

- [ ] Signaling server deployed
- [ ] Server URL configured in app
- [ ] TURN server added (optional)
- [ ] SSL/TLS enabled (wss://)
- [ ] Authentication added (production)
- [ ] Rate limiting enabled (production)
- [ ] Monitoring setup
- [ ] Tested on real devices
- [ ] Tested on different networks
- [ ] Error handling verified
- [ ] Reconnection logic tested

---

**🎉 Your video chat is ready to go live!**

**Next Steps:**
1. Deploy signaling server
2. Update server URL in app
3. Test on real devices
4. Launch! 🚀
