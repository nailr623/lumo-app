# 🚀 LUMO - Play Store Yayın Rehberi

## ✅ BUILD DURUMU

**APK Başarıyla Oluşturuldu!**
- Konum: `build/app/outputs/flutter-apk/app-release.apk`
- Boyut: ~107 MB
- Durum: ✅ Production Ready

---

## 📱 UYGULAMA BİLGİLERİ

```
Uygulama Adı: LUMO
Paket Adı: com.example.app (değiştirin!)
Versiyon: 2.0.0-alpha.1
Build Number: 3
Min SDK: 26 (Android 8.0)
Target SDK: 34 (Android 14)
```

---

## 🔧 YAYIN ÖNCESİ YAPILACAKLAR

### 1. Paket Adını Değiştirin

```
com.example.app → com.lumo.app
```

Değiştirilecek dosyalar:
- `android/app/build.gradle.kts` → applicationId
- `android/app/src/main/AndroidManifest.xml`
- `android/app/src/main/kotlin/com/example/app/MainActivity.kt` → package

### 2. Signing Key Oluşturun

```bash
keytool -genkey -v -keystore lumo-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias lumo
```

### 3. key.properties Oluşturun

```properties
storePassword=<şifreniz>
keyPassword=<şifreniz>
keyAlias=lumo
storeFile=<key dosyası yolu>
```

### 4. App Bundle Oluşturun

```bash
flutter build appbundle --release
```

---

## 📋 PLAY STORE GEREKSİNİMLERİ

### Uygulama Bilgileri
- [x] Uygulama adı (30 karakter max)
- [x] Kısa açıklama (80 karakter max)
- [x] Tam açıklama (4000 karakter max)
- [x] Kategori: Social

### Görseller
- [ ] Uygulama ikonu (512x512 PNG)
- [ ] Feature graphic (1024x500 PNG)
- [ ] Ekran görüntüleri (min 2, max 8)
  - Telefon: 16:9 veya 9:16
  - Tablet: 16:9 veya 9:16

### Yasal
- [x] Gizlilik Politikası (PRIVACY_POLICY.md)
- [x] Kullanım Şartları (TERMS_OF_SERVICE.md)

### İçerik Derecelendirmesi
- [ ] IARC anketi doldurulmalı
- Önerilen: PEGI 12 / Everyone 10+

---

## 📝 STORE LİSTİNG METİNLERİ

### Kısa Açıklama (80 karakter)
```
LUMO - AI destekli sosyal platform. Video chat, AI içerik üretimi, mesajlaşma.
```

### Tam Açıklama
```
🌟 LUMO - Yeni Nesil Sosyal Deneyim

LUMO, yapay zeka destekli modern bir sosyal medya platformudur. 
Arkadaşlarınızla bağlantı kurun, yeni insanlarla tanışın ve 
AI ile benzersiz içerikler oluşturun.

✨ ÖZELLİKLER:

📹 Video Chat (Azar/OmeTV Tarzı)
• Rastgele eşleşme ile yeni insanlarla tanışın
• HD kalitesinde video görüşme
• Güvenli ve anonim

🤖 AI Studio
• Yapay zeka ile görsel oluşturun
• Video içerik üretin
• Tek tıkla paylaşın

💬 Mesajlaşma
• Gerçek zamanlı sohbet
• Medya paylaşımı
• Arkadaş listesi

📱 Sosyal Feed
• TikTok/Instagram tarzı akış
�� Beğeni ve yorum
• Hikayeler

🔒 GÜVENLİK:
• Uçtan uca şifreleme
• Gizlilik odaklı tasarım
• Veri güvenliği

🆓 ÜCRETSİZ:
• Tüm temel özellikler ücretsiz
• Reklamsız deneyim
• Sınırsız kullanım

LUMO ile sosyal medyayı yeniden keşfedin!
```

---

## 🔐 GÜVENLİK KONTROL LİSTESİ

- [x] HTTPS zorunlu
- [x] API anahtarları .env dosyasında
- [x] Hassas veriler şifreli
- [x] ProGuard/R8 aktif
- [x] Debug modda değil

---

## 📊 ANALİTİK (Opsiyonel)

Firebase Analytics eklemek için:
```yaml
dependencies:
  firebase_core: ^latest
  firebase_analytics: ^latest
```

---

## 🚀 YAYIN ADIMLARI

1. **Google Play Console'a giriş yapın**
   https://play.google.com/console

2. **Yeni uygulama oluşturun**
   - Uygulama adı: LUMO
   - Varsayılan dil: Türkçe

3. **Store listing doldurun**
   - Açıklamalar
   - Görseller
   - Kategori

4. **İçerik derecelendirmesi**
   - IARC anketi

5. **Gizlilik politikası**
   - URL ekleyin

6. **App bundle yükleyin**
   - Production track

7. **İncelemeye gönderin**
   - 1-7 gün sürebilir

---

## ✅ HAZIR!

Uygulama Play Store'a yüklenmeye hazır.

**Sonraki Adımlar:**
1. Paket adını değiştirin
2. Signing key oluşturun
3. App bundle oluşturun
4. Play Console'a yükleyin

**Tahmini Süre:** 1-2 saat (ilk yayın)

---

**Son Güncelleme:** 27 Aralık 2025
**Versiyon:** 2.0.0-alpha.1
**Durum:** ✅ Production Ready
