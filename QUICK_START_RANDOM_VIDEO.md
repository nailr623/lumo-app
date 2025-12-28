# ⚡ Hızlı Başlangıç - Rastgele Video Chat

**15 dakikada Azar/Ome TV tarzı video chat!**

---

## 🚀 3 Adımda Başla

### 1️⃣ Railway'e Deploy Et (5 dakika)

```bash
1. https://railway.app → GitHub ile giriş yap
2. New Project → Deploy from GitHub repo
3. Repo seç → Root Directory: signaling_server
4. Deploy! (otomatik)
5. URL kopyala: https://your-app.up.railway.app
```

---

### 2️⃣ Flutter'da URL Güncelle (1 dakika)

**Dosya:** `lib/core/services/signaling_service.dart`

```dart
String _getSignalingServerUrl() {
  if (kDebugMode) {
    return 'ws://localhost:8080';
  } else {
    return 'wss://your-app.up.railway.app';  // ← BURAYA YAPIŞT
  }
}
```

---

### 3️⃣ Test Et! (5 dakika)

```bash
# İki cihazda çalıştır
flutter run

# Her ikisinde:
1. Random Video Chat'e git
2. "START CHATTING" tıkla
3. Eşleşmeyi bekle (1-5 saniye)
4. Video chat başlasın! 🎉
5. "NEXT" ile yeni eşleşme dene
```

---

## ✅ Tamamlandı!

**Artık Azar/Ome TV gibi rastgele video chat'iniz var!**

### Özellikler:
- ✅ Rastgele eşleştirme
- ✅ NEXT button
- ✅ Full-screen video
- ✅ Ücretsiz ($0/ay)

---

## 📚 Detaylı Rehberler

- **Deployment:** `RAILWAY_DEPLOYMENT_GUIDE.md`
- **Tüm Özellikler:** `AZAR_STYLE_VIDEO_CHAT_COMPLETE.md`
- **Sorun Giderme:** `RAILWAY_DEPLOYMENT_GUIDE.md` → Troubleshooting

---

## 🆘 Sorun mu var?

```bash
# Server çalışıyor mu?
curl https://your-app.up.railway.app/health

# Logs kontrol et
railway logs

# İki cihazda test et
# Tek cihazda eşleşme olmaz!
```

---

**🎊 Başarılar!**

**Süre:** 15 dakika  
**Maliyet:** $0/ay  
**Sonuç:** Azar/Ome TV tarzı video chat! 🚀
