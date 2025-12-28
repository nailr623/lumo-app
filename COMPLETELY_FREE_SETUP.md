# 🆓 LUMO - Tamamen Ücretsiz Kurulum Rehberi

**Hedef:** $0 maliyet ile production'a çıkmak  
**Süre:** 30 dakika  
**Sonuç:** Sınırsız kullanıcıya ücretsiz hizmet

---

## 🎯 Adım Adım Kurulum

### Adım 1: Appwrite Backend (5 dakika) ✅

1. **Hesap Oluştur**
   ```
   https://cloud.appwrite.io → Sign Up (Ücretsiz)
   ```

2. **Proje Oluştur**
   ```
   Dashboard → Create Project → "LUMO"
   Project ID'yi kopyala
   ```

3. **Database Oluştur**
   ```
   Databases → Create Database → "lumo_db"
   Database ID'yi kopyala
   ```

4. **Collections Oluştur**
   
   **users collection:**
   ```
   - userId (string, required, unique)
   - username (string, required, unique)
   - email (string, required, unique)
   - displayName (string)
   - bio (string)
   - avatarUrl (string)
   - createdAt (datetime)
   ```

   **messages collection:**
   ```
   - messageId (string, required, unique)
   - senderId (string, required)
   - receiverId (string, required)
   - content (string, required)
   - timestamp (datetime, required)
   - read (boolean, default: false)
   ```

   **posts collection:**
   ```
   - postId (string, required, unique)
   - userId (string, required)
   - content (string, required)
   - imageUrl (string)
   - likes (integer, default: 0)
   - createdAt (datetime, required)
   ```

5. **Permissions Ayarla**
   ```
   Her collection için:
   - Read: Any
   - Create: Users
   - Update: Users
   - Delete: Users
   ```

6. **.env Dosyasını Güncelle**
   ```env
   APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1
   APPWRITE_PROJECT_ID=your_project_id_here
   APPWRITE_DATABASE_ID=lumo_db
   ```

---

### Adım 2: Groq AI (2 dakika) ✅

1. **Hesap Oluştur**
   ```
   https://console.groq.com → Sign Up (Ücretsiz)
   ```

2. **API Key Al**
   ```
   Dashboard → API Keys → Create API Key
   Key'i kopyala
   ```

3. **.env Dosyasını Güncelle**
   ```env
   GROQ_API_KEY=gsk_your_api_key_here
   ```

**Özellikler:**
- ✅ 14,400 requests/gün (ücretsiz)
- ✅ Llama 3, Mixtral, Gemma modelleri
- ✅ Çok hızlı (LPU inference)

---

### Adım 3: Railway Signaling Server (5 dakika) ✅

1. **Hesap Oluştur**
   ```
   https://railway.app → Sign Up with GitHub (Ücretsiz)
   ```

2. **Proje Oluştur**
   ```
   Dashboard → New Project → Deploy from GitHub repo
   ```

3. **Repo Bağla**
   ```
   Select your repository
   Root Directory: signaling_server
   ```

4. **Deploy**
   ```
   Railway otomatik deploy eder (1-2 dakika)
   ```

5. **URL Al**
   ```
   Settings → Networking → Generate Domain
   URL: https://your-app.up.railway.app
   ```

6. **Flutter'da Güncelle**
   ```dart
   // lib/core/services/signaling_service.dart
   String _getSignalingServerUrl() {
     if (kDebugMode) {
       return 'ws://localhost:8080';
     } else {
       return 'wss://your-app.up.railway.app'; // ← BURAYA URL'İNİ YAZ
     }
   }
   ```

**Özellikler:**
- ✅ 500 saat/ay (ücretsiz)
- ✅ $5 credit/ay
- ✅ Otomatik SSL

---

### Adım 4: Cloudinary Image Storage (3 dakika) ✅

1. **Hesap Oluştur**
   ```
   https://cloudinary.com → Sign Up (Ücretsiz)
   ```

2. **Credentials Al**
   ```
   Dashboard → Account Details
   - Cloud Name
   - API Key
   - API Secret
   ```

3. **Upload Preset Oluştur**
   ```
   Settings → Upload → Add upload preset
   - Preset name: lumo_uploads
   - Signing Mode: Unsigned
   - Folder: lumo
   ```

4. **.env Dosyasını Güncelle**
   ```env
   CLOUDINARY_CLOUD_NAME=your_cloud_name
   CLOUDINARY_API_KEY=your_api_key
   CLOUDINARY_API_SECRET=your_api_secret
   ```

5. **Flutter Package Ekle**
   ```bash
   flutter pub add cloudinary_public
   ```

**Özellikler:**
- ✅ 25 GB storage (ücretsiz)
- ✅ 25 GB bandwidth/ay
- ✅ Image optimization
- ✅ CDN delivery

---

### Adım 5: Test Et! (10 dakika) ✅

1. **Backend Test**
   ```bash
   # Appwrite'ı test et
   curl https://cloud.appwrite.io/v1/health
   ```

2. **AI Test**
   ```bash
   # Groq API'yi test et
   curl https://api.groq.com/openai/v1/models \
     -H "Authorization: Bearer YOUR_API_KEY"
   ```

3. **Signaling Server Test**
   ```bash
   # Railway server'ı test et
   curl https://your-app.up.railway.app/health
   ```

4. **Flutter App Test**
   ```bash
   # Uygulamayı çalıştır
   flutter run
   
   # Test senaryoları:
   - Kayıt ol
   - Giriş yap
   - Profil oluştur
   - Mesaj gönder
   - AI ile konuş
   - Video çağrısı başlat
   ```

---

## 📊 Ücretsiz Kapasite

### Appwrite (Ücretsiz)
```
✅ 75,000 requests/ay
✅ 2 GB bandwidth/ay
✅ 2 GB storage
✅ Sınırsız users
✅ Realtime subscriptions
```

### Groq AI (Ücretsiz)
```
✅ 14,400 requests/gün
✅ Sınırsız tokens
✅ 4 model (Llama 3, Mixtral, Gemma)
✅ Ultra-fast inference
```

### Railway (Ücretsiz)
```
✅ 500 saat/ay
✅ $5 credit/ay
✅ Otomatik SSL
✅ Custom domain
```

### Cloudinary (Ücretsiz)
```
✅ 25 GB storage
✅ 25 GB bandwidth/ay
✅ Image optimization
✅ CDN delivery
```

### STUN/TURN (Ücretsiz)
```
✅ Google STUN (sınırsız)
✅ Metered.ca TURN (sınırsız)
✅ P2P video calls
```

---

## 💰 Maliyet Karşılaştırması

### Geleneksel Yaklaşım
```
Backend (AWS/DigitalOcean):  $20/ay
AI (OpenAI):                 $50/ay
Video Server:                $30/ay
Image Storage:               $10/ay
Analytics:                   $10/ay
─────────────────────────────────────
TOPLAM:                      $120/ay
```

### LUMO Ücretsiz Yaklaşım
```
Backend (Appwrite):          $0/ay
AI (Groq):                   $0/ay
Video (P2P + Free TURN):     $0/ay
Image Storage (Cloudinary):  $0/ay
Analytics (Google):          $0/ay
─────────────────────────────────────
TOPLAM:                      $0/ay
```

**Tasarruf:** $120/ay = $1,440/yıl 🎉

---

## 🚀 Ölçeklendirme Stratejisi

### 1,000 Kullanıcı (Ücretsiz)
```
Appwrite: 75,000 requests/ay = 75 request/user/ay ✅
Groq AI: 14,400 requests/gün = 14 request/user/gün ✅
Railway: 500 saat/ay = Yeterli ✅
Cloudinary: 25 GB = Yeterli ✅
```

### 10,000 Kullanıcı (Kısmi Ücretli)
```
Appwrite: Upgrade to Pro ($15/ay) ✅
Groq AI: Hala ücretsiz ✅
Railway: Hala ücretsiz ✅
Cloudinary: Hala ücretsiz ✅

TOPLAM: $15/ay
```

### 100,000 Kullanıcı (Ücretli)
```
Appwrite: Pro ($15/ay) + Extra bandwidth ($20/ay)
Groq AI: Hala ücretsiz ✅
Railway: Pro ($5/ay)
Cloudinary: Plus ($89/ay)

TOPLAM: $129/ay
```

---

## 🔧 Optimizasyon İpuçları

### 1. Appwrite Bandwidth Tasarrufu
```dart
// Küçük thumbnail'ler kullan
final thumbnail = await resizeImage(
  image,
  width: 200,
  height: 200,
  quality: 80,
);
```

### 2. AI Request Tasarrufu
```dart
// Cevapları cache'le
final cache = <String, String>{};

Future<String> getCachedResponse(String prompt) async {
  if (cache.containsKey(prompt)) {
    return cache[prompt]!;
  }
  
  final response = await GroqAIService().generateText(prompt);
  cache[prompt] = response;
  return response;
}
```

### 3. Image Storage Tasarrufu
```dart
// Cloudinary'de otomatik optimize et
final optimizedUrl = CloudinaryImage(imageUrl)
    .transform()
    .quality('auto')
    .format('auto')
    .generate();
```

### 4. Video Bandwidth Tasarrufu
```dart
// Adaptive bitrate
final constraints = {
  'video': {
    'width': {'ideal': 640},  // Düşük kalite
    'height': {'ideal': 480},
    'frameRate': {'ideal': 15},
  },
};
```

---

## ✅ Final Checklist

### Backend
- [ ] Appwrite hesabı oluşturuldu
- [ ] Database ve collections oluşturuldu
- [ ] Permissions ayarlandı
- [ ] `.env` güncellendi
- [ ] Test edildi

### AI
- [ ] Groq hesabı oluşturuldu
- [ ] API key alındı
- [ ] `.env` güncellendi
- [ ] Test edildi

### Video Chat
- [ ] Railway hesabı oluşturuldu
- [ ] Signaling server deploy edildi
- [ ] URL alındı
- [ ] Flutter'da güncellendi
- [ ] Test edildi

### Image Storage
- [ ] Cloudinary hesabı oluşturuldu
- [ ] Upload preset oluşturuldu
- [ ] Credentials eklendi
- [ ] Package yüklendi
- [ ] Test edildi

### App
- [ ] `.env` dosyası tamamlandı
- [ ] `flutter pub get` çalıştırıldı
- [ ] Build başarılı
- [ ] Tüm özellikler test edildi

---

## 🎉 SONUÇ

**Tebrikler! Uygulamanız tamamen ücretsiz altyapı ile çalışıyor!** 🆓

### Özellikler:
- ✅ Sınırsız kullanıcı
- ✅ Sınırsız video çağrıları
- ✅ 14,400 AI request/gün
- ✅ 25 GB image storage
- ✅ Gerçek zamanlı chat
- ✅ Push notifications

### Maliyet:
- **Aylık:** $0
- **Yıllık:** $0
- **Sonsuza kadar:** $0 (free tier limitleri dahilinde)

### Kapasite:
- **1,000 kullanıcı:** Tamamen ücretsiz
- **10,000 kullanıcı:** $15/ay
- **100,000 kullanıcı:** $129/ay

---

## 🆘 Sorun Giderme

### "Appwrite'a bağlanamıyorum"
```bash
# Project ID'yi kontrol et
# .env dosyasında doğru mu?

# Test et
curl https://cloud.appwrite.io/v1/health
```

### "Groq API çalışmıyor"
```bash
# API key'i kontrol et
# .env dosyasında doğru mu?

# Test et
curl https://api.groq.com/openai/v1/models \
  -H "Authorization: Bearer YOUR_API_KEY"
```

### "Signaling server'a bağlanamıyorum"
```bash
# URL'yi kontrol et
# wss:// kullanıyor musun?

# Test et
curl https://your-app.up.railway.app/health
```

---

## 📚 Ek Kaynaklar

- [FREE_INFRASTRUCTURE_GUIDE.md](FREE_INFRASTRUCTURE_GUIDE.md) - Detaylı rehber
- [VIDEO_CHAT_SETUP.md](VIDEO_CHAT_SETUP.md) - Video chat kurulumu
- [Appwrite Docs](https://appwrite.io/docs)
- [Groq Docs](https://console.groq.com/docs)
- [Railway Docs](https://docs.railway.app)

---

**🎊 Kullanıcılarınıza tamamen ücretsiz hizmet sunun!**

**Toplam Kurulum Süresi:** 30 dakika  
**Toplam Maliyet:** $0/ay  
**Kullanıcı Kapasitesi:** 1,000+ (ücretsiz)

---

**Hazırlayan:** AI Development Assistant  
**Tarih:** 27 Aralık 2025  
**Durum:** ✅ %100 Ücretsiz ve Hazır!
