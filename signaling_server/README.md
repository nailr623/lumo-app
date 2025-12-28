# 🎥 LUMO Random Video Chat - Signaling Server

**Azar/Ome TV Style Random Matching System**

WebRTC signaling server with random user matching for video chat.

---

## 🌟 Features

- ✅ **Random User Matching** - Azar/Ome TV style
- ✅ **WebRTC Signaling** - Offer/Answer/ICE exchange
- ✅ **Queue Management** - Automatic matchmaking
- ✅ **Gender Filtering** - Optional (can be extended)
- ✅ **Active Call Tracking** - Monitor connections
- ✅ **Health Check Endpoint** - `/health`
- ✅ **Auto Reconnection** - Handle disconnects
- ✅ **Production Ready** - Error handling & logging

---

## 🚀 Quick Deploy

### Railway (Recommended) ⭐

**5 minutes, $0/month**

```bash
1. Go to https://railway.app
2. Login with GitHub
3. New Project → Deploy from GitHub repo
4. Select your repo
5. Set Root Directory: signaling_server
6. Deploy! (automatic)
7. Get URL: https://your-app.up.railway.app
```

**Detailed Guide:** See `../RAILWAY_DEPLOYMENT_GUIDE.md`

---

## 📡 API Endpoints

### Health Check
```bash
GET /health

Response:
{
  "status": "ok",
  "clients": 5,
  "waiting": 2,
  "active_calls": 1
}
```

### WebSocket Messages

#### 1. Register
```json
{
  "type": "register",
  "userId": "user123",
  "gender": "any",
  "country": "TR"
}
```

#### 2. Find Match
```json
{
  "type": "find-match",
  "from": "user123"
}
```

**Response (when match found):**
```json
{
  "type": "match-found",
  "partnerId": "user456",
  "initiator": true
}
```

#### 3. Next Match
```json
{
  "type": "next-match",
  "from": "user123"
}
```

---

## 🏗️ Architecture

```
┌─────────────┐         ┌──────────────────┐         ┌─────────────┐
│   User A    │◄───────►│  Signaling       │◄───────►│   User B    │
│  (Flutter)  │  WebSocket  Server (Node.js) │  WebSocket  (Flutter)  │
└─────────────┘         └──────────────────┘         └─────────────┘
      │                                                      │
      │                                                      │
      └──────────────────► P2P Video ◄─────────────────────┘
                          (WebRTC)
```

---

## 📊 Capacity

### Free Tier (Railway)
```
Concurrent Users:    100+
Bandwidth:          ~100 MB/hour
Uptime:             500 hours/month
Cost:               $0/month
```

---

## 🧪 Testing

### Test Health Check
```bash
curl http://localhost:8080/health
```

### Local Development
```bash
npm install
npm start
```

---

## 📚 Resources

- [WebRTC Docs](https://webrtc.org)
- [Railway Docs](https://docs.railway.app)
- [Deployment Guide](../RAILWAY_DEPLOYMENT_GUIDE.md)

---

**🎊 Happy Matching!**

Built with ❤️ for LUMO  
**Status:** ✅ Production Ready
