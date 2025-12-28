# 🚀 LUMO - PLAY STORE YAYIN REHBERİ

## ✅ Hazırlık Durumu

| Gereksinim | Durum |
|------------|-------|
| APK Build | ✅ Hazır |
| Release Keystore | ✅ Oluşturuldu |
| Signing Config | ✅ Ayarlandı |
| Privacy Policy | ✅ Mevcut |
| Terms of Service | ✅ Mevcut |
| App Icons | ✅ Tüm boyutlar |
| ProGuard | ✅ Aktif |

---

## 📋 ADIM ADIM YAYIN

### 1️⃣ Backend Kurulumu (15 dakika)

#### Appwrite Cloud (Ücretsiz)
1. https://cloud.appwrite.io adresine git
2. Yeni proje oluştur: "Lumo"
3. Database oluştur: "lumo_db"
4. Collections oluştur:
   - users
   - conversations
   - messages
   - posts
   - notifications
   - friends

5. `.env` dosyasını güncelle:
```
APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1
APPWRITE_PROJECT_ID=<proje_id>
APPWRITE_DATABASE_ID=lumo_db
```

#### Signaling Server (Ücretsiz - Railway)
1. https://railway.app adresine git
2. GitHub ile giriş yap
3. "New Project" > "Deploy from GitHub"
4. `signaling_server` klasörünü seç
5. Deploy et
6. URL'i `.env` dosyasına ekle:
```
SIGNALING_SERVER_URL=wss://your-app.railway.app
```

### 2️⃣ APK/AAB Build (5 dakika)

```bash
# APK için (test amaçlı)
BUILD_RELEASE.bat

# AAB için (Play Store)
BUILD_AAB.bat
```

### 3️⃣ Google Play Console (30 dakika)

1. https://play.google.com/console adresine git
2. Geliştirici hesabı oluştur (25$ tek seferlik)
3. "Uygulama oluştur" tıkla
4. Bilgileri doldur:
   - Uygulama adı: Lumo
   - Varsayılan dil: Türkçe
   - Uygulama türü: Uygulama
   - Kategori: Sosyal

### 4️⃣ Store Listing

#### Gerekli Görseller:
- **Uygulama simgesi**: 512x512 PNG
- **Öne çıkan grafik**: 1024x500 PNG
- **Ekran görüntüleri**: En az 2 adet (telefon)

#### Açıklamalar:
- `PLAY_STORE_LISTING.md` dosyasından kopyala

### 5️⃣ İçerik Derecelendirmesi

Anketi doldur:
- Şiddet: Hayır
- Cinsel içerik: Hayır
- Kontrollü madde: Hayır
- Kullanıcı etkileşimi: Evet (video chat)

Sonuç: **Teen (13+)**

### 6️⃣ Veri Güvenliği Formu

- Veri toplama: Evet (email, mesajlar)
- Veri paylaşımı: Hayır
- Şifreleme: Evet
- Silme seçeneği: Evet

### 7️⃣ AAB Yükleme

1. "Üretim" > "Yeni sürüm oluştur"
2. `app-release.aab` dosyasını yükle
3. Sürüm notları ekle:
```
Lumo v1.0.0 - İlk Sürüm

🎥 Rastgele video sohbet
💬 Anlık mesajlaşma
🎨 AI görsel/video üretimi
📱 Sosyal akış
```

### 8️⃣ İncelemeye Gönder

1. Tüm bölümleri kontrol et (yeşil tik)
2. "İncelemeye gönder" tıkla
3. 1-7 gün bekle

---

## 🔑 ÖNEMLİ DOSYALAR

| Dosya | Konum | Açıklama |
|-------|-------|----------|
| Keystore | `android/app/keystore/lumo-release.jks` | **YEDEKLE!** |
| Keystore şifresi | `android/app/keystore/keystore.properties` | **GİZLİ TUT!** |
| APK | `build/app/outputs/flutter-apk/app-release.apk` | Test için |
| AAB | `build/app/outputs/bundle/release/app-release.aab` | Play Store için |

---

## ⚠️ UYARILAR

1. **KEYSTORE'U YEDEKLE!**
   - Kaybedersen güncelleme yayınlayamazsın
   - Güvenli bir yerde sakla (Google Drive, USB)

2. **ŞİFRELERİ UNUTMA!**
   - `keystore.properties` dosyasını yedekle
   - Şifreleri bir yere not et

3. **BACKEND HAZIR OLMALI!**
   - Appwrite çalışıyor olmalı
   - Signaling server aktif olmalı

---

## 📞 DESTEK

Sorun yaşarsan:
- Appwrite Docs: https://appwrite.io/docs
- Flutter Docs: https://docs.flutter.dev
- Play Console Help: https://support.google.com/googleplay/android-developer

---

## ✅ CHECKLIST

- [ ] Appwrite kuruldu
- [ ] Signaling server deploy edildi
- [ ] .env dosyası güncellendi
- [ ] AAB build edildi
- [ ] Play Console hesabı açıldı
- [ ] Store listing dolduruldu
- [ ] Ekran görüntüleri yüklendi
- [ ] İçerik derecelendirmesi yapıldı
- [ ] Veri güvenliği formu dolduruldu
- [ ] AAB yüklendi
- [ ] İncelemeye gönderildi

🎉 **Tebrikler! Uygulamanız yayında!**
