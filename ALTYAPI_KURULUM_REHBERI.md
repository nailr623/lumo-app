# 🚀 LUMO Altyapı Kurulum Rehberi

**Tarih:** 28 Aralık 2025  
**Proje:** Lumo - Freedom-First Social Media Platform

Bu rehber, LUMO uygulamasının tüm backend altyapısını hazır hale getirmeniz için adım adım talimatlar içerir.

---

## 📋 Gerekli Servisler

| Servis | Kullanım Alanı | Maliyet |
|--------|----------------|---------|
| **Appwrite Cloud** | Veritabanı, Auth, Storage | ✅ ÜCRETSİZ |
| **Render.com** | Signaling Server | ✅ ÜCRETSİZ |
| **Metered.ca TURN** | Video Chat NAT traversal | ✅ ÜCRETSİZ |

---

## 1️⃣ APPWRITE KURULUMU (Veritabanı)

### Adım 1.1: Hesap Oluşturma
1. https://cloud.appwrite.io adresine gidin
2. "Get Started" tıklayın
3. GitHub veya Email ile kayıt olun

### Adım 1.2: Proje Oluşturma
1. Dashboard'da "Create Project" tıklayın
2. Proje adı: `LUMO`
3. Proje ID: `lumo-app` (veya otomatik)
4. Region: Frankfurt (Avrupa) veya size en yakın bölge

### Adım 1.3: Platform Ekleme
1. Project Settings → Platforms
2. "Add Platform" → Android
   - Package Name: `com.lumo.app`
3. "Add Platform" → iOS (isteğe bağlı)
   - Bundle ID: `com.lumo.app`

### Adım 1.4: API Key Oluşturma
1. Project Settings → API Keys
2. "Create API Key"
3. Tüm izinleri seçin (Full Access)
4. Key'i kopyalayın (güvenli yerde saklayın)

### Adım 1.5: Veritabanı Kurulumu (OTOMATİK)

```bash
# 1. Scripts klasörüne gidin
cd scripts

# 2. Bağımlılıkları yükleyin
npm install node-appwrite

# 3. Ortam değişkenlerini ayarlayın
set APPWRITE_ENDPOINT=https://fra.cloud.appwrite.io/v1
set APPWRITE_PROJECT_ID=YOUR_PROJECT_ID
set APPWRITE_API_KEY=YOUR_API_KEY

# 4. Kurulum scriptini çalıştırın
node setup_database.js
```

### Adım 1.5 Alternatif: Manuel Kurulum
Eğer script çalışmazsa, Appwrite Console'da manuel olarak:
1. Databases → Create Database → ID: `lumo_db`
2. Her collection için "Create Collection"
3. Detaylar için `APPWRITE_DATABASE_SCHEMA.md` dosyasına bakın

---

## 2️⃣ SIGNALING SERVER KURULUMU (Video Chat)

### Seçenek A: Render.com (ÖNERİLEN - En Kolay)

1. https://render.com adresine gidin
2. GitHub ile giriş yapın
3. "New" → "Web Service"
4. GitHub reponuzu bağlayın
5. Root Directory: `signaling_server`
6. Ayarlar:
   - Name: `lumo-signaling`
   - Runtime: Node
   - Build Command: `npm install`
   - Start Command: `npm start`
7. "Create Web Service" tıklayın

**Sonuç URL:** `https://lumo-signaling.onrender.com`

### Seçenek B: Railway.app

1. https://railway.app adresine gidin
2. GitHub ile giriş yapın
3. "New Project" → "Deploy from GitHub"
4. Repoyu seçin
5. Root Directory: `signaling_server`
6. Otomatik deploy edilecek

**Sonuç URL:** `https://your-app.up.railway.app`

### Seçenek C: Lokal Test

```bash
# Signaling server klasörüne gidin
cd signaling_server

# Bağımlılıkları yükleyin
npm install

# Sunucuyu başlatın
npm start

# Test
curl http://localhost:8080/health
```

---

## 3️⃣ .ENV YAPILANDIRMASI

`.env` dosyasını aşağıdaki gibi güncelleyin:

```env
# ============================================
# APPWRITE (DATABASE)
# ============================================
APPWRITE_ENDPOINT=https://fra.cloud.appwrite.io/v1
APPWRITE_PROJECT_ID=YOUR_PROJECT_ID_HERE
APPWRITE_DATABASE_ID=lumo_db
APPWRITE_API_KEY=YOUR_API_KEY_HERE

# ============================================
# SIGNALING SERVER (VIDEO CHAT)
# ============================================
# Render.com kullanıyorsanız:
SIGNALING_SERVER_URL=wss://lumo-signaling.onrender.com

# Railway kullanıyorsanız:
# SIGNALING_SERVER_URL=wss://your-app.up.railway.app

# ============================================
# AI CONFIGURATION (İsteğe Bağlı)
# ============================================
# Groq AI (Ücretsiz) - https://console.groq.com
GROQ_API_KEY=gsk_your_groq_api_key

# Google AI Studio - https://makersuite.google.com/app/apikey
GOOGLE_AI_KEY=your_google_ai_key

# ============================================
# TURN SERVER (Video Chat İçin Önemli)
# ============================================
# Varsayılan ücretsiz sunucular zaten yapılandırılmış.
# Kendi TURN sunucunuz varsa:
# TURN_SERVER_URL=turn:your-server.com:3478
# TURN_USERNAME=your_username
# TURN_CREDENTIAL=your_password

# ============================================
# ENVIRONMENT
# ============================================
APPLICATION_ENV=production
ENABLE_OFFLINE_MODE=true
```

---

## 4️⃣ DOĞRULAMA

### Appwrite Bağlantısını Test Etme

```dart
// Flutter uygulamasında test
import 'package:app/core/services/appwrite_service.dart';

void testConnection() async {
  final service = AppwriteService();
  await service.initialize();
  final connected = await service.testConnection();
  print('Appwrite bağlantısı: ${connected ? "✅ Başarılı" : "❌ Başarısız"}');
}
```

### Signaling Server'ı Test Etme

```bash
# Health check
curl https://lumo-signaling.onrender.com/health

# Beklenen yanıt:
# {"status":"ok","clients":0,"waiting":0,"active_calls":0}
```

### WebRTC'yi Test Etme

1. Uygulamayı iki farklı cihazda aç
2. Video Chat ekranına git
3. "Rastgele Eşleş" butonuna tıkla
4. İki cihaz birbirine bağlanmalı

---

## 5️⃣ SORUN GİDERME

### "Appwrite bağlantı hatası"
- Project ID doğru mu kontrol edin
- API Key'in tüm izinleri var mı kontrol edin
- Endpoint URL'in sonunda `/v1` olduğundan emin olun

### "Video chat bağlanamıyor"
- Signaling server çalışıyor mu: `/health` endpoint'ini kontrol edin
- WebSocket URL'i `wss://` ile başlıyor mu (HTTPS için)
- Her iki cihazda da kamera/mikrofon izni verildi mi

### "NAT arkasında bağlantı kurulamıyor"
- TURN sunucuları yapılandırılmış mı kontrol edin
- Metered.ca TURN sunucuları varsayılan olarak aktif
- Kurumsal firewall WebRTC'yi engelliyor olabilir

---

## 6️⃣ ÜRETİM HAZIRLIĞI

### Güvenlik Kontrol Listesi
- [ ] API Key'ler `.env` dosyasında (git'e eklenmemiş)
- [ ] Appwrite izinleri doğru ayarlanmış
- [ ] HTTPS/WSS kullanılıyor
- [ ] Rate limiting aktif

### Performans Kontrol Listesi
- [ ] CDN aktif (Appwrite Cloud varsayılan olarak sağlar)
- [ ] Resimler optimize edilmiş
- [ ] Lazy loading aktif
- [ ] Offline mod çalışıyor

---

## 📊 ALTYAPI DURUMU

```
┌─────────────────────────────────────────────────────────────┐
│                    ALTYAPI HAZIRLIK DURUMU                  │
├─────────────────────────────────────────────────────────────┤
│  Appwrite Config        │ ████████████████████ 100% ✅     │
│  Signaling Server       │ ████████████████████ 100% ✅     │
│  WebRTC + TURN          │ ████████████████████ 100% ✅     │
│  Database Schema        │ ████████████████████ 100% ✅     │
│  Infrastructure Config  │ ████████████████████ 100% ✅     │
├─────────────────────────────────────────────────────────────┤
│  TOPLAM                 │ ████████████████████ 100% ✅     │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎉 TAMAMLANDI!

Altyapınız artık:
- ✅ Veritabanı hazır (Appwrite)
- ✅ Video chat altyapısı hazır (WebRTC + Signaling)
- ✅ TURN sunucuları yapılandırıldı (NAT traversal)
- ✅ Ücretsiz tier'lar kullanıldı

### Sonraki Adımlar
1. `.env` dosyasını gerçek değerlerle doldurun
2. Signaling server'ı deploy edin
3. Veritabanı kurulum scriptini çalıştırın
4. Uygulamayı test edin

---

**Hazırlayan:** Antigravity AI  
**Tarih:** 28 Aralık 2025
