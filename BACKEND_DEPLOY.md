# 🚀 LUMO Backend Deploy Rehberi

## Toplam Süre: ~15 dakika | Maliyet: $0

---

## 1️⃣ APPWRITE KURULUMU (10 dakika)

### Adım 1: Hesap Oluştur
1. https://cloud.appwrite.io adresine git
2. "Get Started" tıkla
3. GitHub/Google ile kayıt ol

### Adım 2: Proje Oluştur
1. "Create Project" tıkla
2. Proje adı: `Lumo`
3. Region: `Frankfurt` (Türkiye'ye yakın)
4. "Create" tıkla

### Adım 3: Project ID'yi Kopyala
1. Sol menüden "Settings" tıkla
2. "Project ID" değerini kopyala
3. `.env` dosyasına yapıştır:
```
APPWRITE_PROJECT_ID=<kopyaladığın_id>
```

### Adım 4: API Key Oluştur
1. Settings > "API Keys" tıkla
2. "Create API Key" tıkla
3. Name: `Lumo Server`
4. Scopes: Hepsini seç (Select All)
5. "Create" tıkla
6. Key'i kopyala (bir daha göremezsin!)

### Adım 5: Database Oluştur (Otomatik)
```bash
cd scripts
npm install node-appwrite
# setup_appwrite.js dosyasındaki değişkenleri doldur
node setup_appwrite.js
```

### Adım 5 (Alternatif): Manuel Database Oluştur
1. Sol menüden "Databases" tıkla
2. "Create Database" → ID: `lumo_db`
3. Şu collection'ları oluştur:
   - `users`
   - `conversations`
   - `messages`
   - `posts`
   - `friends`
   - `notifications`
   - `video_calls`

### Adım 6: Authentication Ayarla
1. Sol menüden "Auth" tıkla
2. "Settings" sekmesi
3. Email/Password: ✅ Enabled
4. (Opsiyonel) Google OAuth ekle

### Adım 7: Platform Ekle
1. Settings > "Platforms" tıkla
2. "Add Platform" > "Flutter"
3. Android package: `com.lumo.app`
4. iOS bundle: `com.lumo.app`

---

## 2️⃣ SIGNALING SERVER (5 dakika)

### Seçenek A: Railway (Önerilen)

1. https://railway.app adresine git
2. GitHub ile giriş yap
3. "New Project" tıkla
4. "Deploy from GitHub repo" seç
5. Bu repo'yu seç, `signaling_server` klasörünü göster
6. Deploy otomatik başlar
7. "Settings" > "Networking" > "Generate Domain"
8. URL'i kopyala (örn: `lumo-signaling.up.railway.app`)

### Seçenek B: Render (Alternatif)

1. https://render.com adresine git
2. GitHub ile giriş yap
3. "New" > "Web Service"
4. Repo'yu seç
5. Root Directory: `signaling_server`
6. Build Command: `npm install`
7. Start Command: `node server.js`
8. "Create Web Service"

### Seçenek C: Lokal Test

```bash
cd signaling_server
npm install
npm start
# Server: ws://localhost:8080
```

---

## 3️⃣ .ENV DOSYASINI GÜNCELLE

```env
# Appwrite
APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1
APPWRITE_PROJECT_ID=<senin_project_id>
APPWRITE_DATABASE_ID=lumo_db
APPWRITE_API_KEY=<senin_api_key>
APPLICATION_ENV=production

# Signaling Server
SIGNALING_SERVER_URL=wss://<senin-railway-url>.up.railway.app

# AI (Ücretsiz - API key gerekmez)
# Pollinations API otomatik çalışır
```

---

## 4️⃣ YENİ BUILD AL

```bash
cd app
flutter clean
flutter pub get
flutter build appbundle --release
```

---

## ✅ KONTROL LİSTESİ

- [ ] Appwrite hesabı oluşturuldu
- [ ] Proje oluşturuldu
- [ ] Project ID kopyalandı
- [ ] API Key oluşturuldu
- [ ] Database oluşturuldu
- [ ] Collections oluşturuldu
- [ ] Auth ayarlandı
- [ ] Platform eklendi
- [ ] Signaling server deploy edildi
- [ ] .env güncellendi
- [ ] Yeni AAB build alındı

---

## 🔗 FAYDALI LİNKLER

- Appwrite Console: https://cloud.appwrite.io
- Railway Dashboard: https://railway.app/dashboard
- Render Dashboard: https://dashboard.render.com
- Appwrite Docs: https://appwrite.io/docs

---

## 🆘 SORUN GİDERME

### "Connection refused" hatası
- Signaling server URL'ini kontrol et
- `wss://` ile başladığından emin ol

### "Unauthorized" hatası
- API Key'in doğru olduğundan emin ol
- Project ID'nin doğru olduğundan emin ol

### "Collection not found" hatası
- Database ID'nin `lumo_db` olduğundan emin ol
- Collection'ların oluşturulduğundan emin ol

---

## 📊 ÜCRETSİZ LİMİTLER

| Servis | Ücretsiz Limit |
|--------|----------------|
| Appwrite Cloud | 75K requests/month, 2GB storage |
| Railway | 500 hours/month, 512MB RAM |
| Render | 750 hours/month |
| Pollinations AI | Sınırsız |

Bu limitler ~100K kullanıcıya kadar yeterli!
