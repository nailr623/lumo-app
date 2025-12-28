# 🚀 LUMO - Hızlı Kurulum Rehberi

**100 Milyon Kullanıcı - $0/ay**

---

## ⚡ TEK TIKLA KURULUM

```batch
# Windows'ta çalıştır:
scripts\FULL_SETUP.bat
```

Bu script otomatik olarak:
1. ✅ Flutter bağımlılıklarını yükler
2. ✅ Node.js bağımlılıklarını yükler
3. ✅ .env dosyasını oluşturur
4. ✅ Appwrite database'i kurar
5. ✅ Signaling server'ı deploy eder
6. ✅ APK build eder

---

## 📋 MANUEL KURULUM

### Adım 1: Gereksinimler

```bash
# Flutter (3.0+)
flutter --version

# Node.js (18+)
node --version

# Git
git --version
```

### Adım 2: Proje Kurulumu

```bash
# Bağımlılıkları yükle
flutter pub get

# .env dosyasını oluştur
copy .env.example .env

# .env dosyasını düzenle
notepad .env
```

### Adım 3: .env Yapılandırması

```env
# Appwrite (cloud.appwrite.io veya self-hosted)
APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1
APPWRITE_PROJECT_ID=lumo
APPWRITE_DATABASE_ID=lumo_db
APPWRITE_API_KEY=your_api_key_here

# Groq AI (ücretsiz: console.groq.com)
GROQ_API_KEY=your_groq_api_key

# Signaling Server (Railway deploy sonrası)
SIGNALING_SERVER_URL=wss://your-app.up.railway.app
```

### Adım 4: Appwrite Database

```bash
# Script ile otomatik kurulum
cd scripts
npm install node-appwrite dotenv
node setup_appwrite_database.js
```

**Veya** Appwrite Console'dan manuel:
1. https://cloud.appwrite.io
2. Database → Create Database (ID: lumo_db)
3. APPWRITE_DATABASE_SCHEMA.md'deki collection'ları oluştur

### Adım 5: Signaling Server

```bash
# Railway'e deploy
scripts\deploy_signaling_server.bat
```

**Veya** manuel:
1. https://railway.app
2. New Project → Deploy from GitHub
3. signaling_server klasörünü seç
4. Deploy

### Adım 6: Test

```bash
# Uygulamayı çalıştır
flutter run

# APK build
flutter build apk --release
```

---

## 🆓 ÜCRETSİZ SERVİSLER

| Servis | Kullanım | Maliyet |
|--------|----------|---------|
| Appwrite Cloud | 75K request/ay | $0 |
| Railway | 500 saat/ay | $0 |
| Groq AI | 14,400 request/gün | $0 |
| Google STUN | Sınırsız | $0 |
| Open Relay TURN | Sınırsız | $0 |
| Cloudflare CDN | Sınırsız | $0 |

**TOPLAM: $0/ay**

---

## 🔧 ÖNEMLİ DOSYALAR

```
app/
├── .env                          # Yapılandırma
├── lib/
│   └── core/
│       ├── config/
│       │   └── appwrite_config.dart
│       └── services/
│           ├── signaling_service.dart
│           ├── webrtc_manager.dart
│           └── groq_ai_service.dart
├── scripts/
│   ├── FULL_SETUP.bat           # Tek tıkla kurulum
│   ├── deploy_signaling_server.bat
│   └── setup_appwrite_database.js
└── signaling_server/
    └── server.js                 # WebSocket server
```

---

## 🚨 SORUN GİDERME

### "Appwrite bağlantı hatası"
```bash
# .env dosyasını kontrol et
# APPWRITE_ENDPOINT doğru mu?
# APPWRITE_PROJECT_ID doğru mu?
```

### "Video chat çalışmıyor"
```bash
# Signaling server deploy edildi mi?
# signaling_service.dart'ta URL güncellendi mi?
# TURN sunucuları aktif mi?
```

### "AI çalışmıyor"
```bash
# GROQ_API_KEY .env'de var mı?
# console.groq.com'dan API key al
```

---

## 📚 DETAYLI DÖKÜMANLAR

- `100M_USERS_FREE_PLAN.md` - Ölçeklendirme planı
- `ORACLE_CLOUD_FREE_SETUP.md` - Self-hosted kurulum
- `APPWRITE_DATABASE_SCHEMA.md` - Database şeması
- `RAILWAY_DEPLOYMENT_GUIDE.md` - Server deployment

---

## ✅ HAZIR!

Kurulum tamamlandıktan sonra:

1. `flutter run` ile test et
2. `flutter build apk --release` ile APK oluştur
3. Play Store'a yükle
4. 100 milyon kullanıcıya ulaş! 🎉

**Maliyet: $0/ay - Sonsuza kadar ücretsiz!**
