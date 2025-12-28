# 🚀 LUMO V3 - Build & Test Pipeline Dokümantasyonu

## 📋 Genel Bakış

Lumo V3 için tam otomatik build ve test pipeline'ları hazırlanmıştır. Tek tıkla veya komut satırından kolayca çalıştırılabilir.

---

## 🛠️ Mevcut Pipeline'lar

### 1. **Full Build Pipeline** (PowerShell)
**Dosya:** `build_pipeline.ps1`  
**Kullanım:** Sağ tık → "Run with PowerShell"

**Adımlar:**
1. ✅ Flutter Doctor kontrolü
2. ✅ Dependencies güncelleme
3. ✅ Clean build
4. ✅ Kod analizi
5. ✅ Format kontrolü
6. ✅ Testler (varsa)
7. ✅ Release APK build
8. ✅ APK'yı masaüstüne kopyalama

**Çıktı:**
- `build/app/outputs/flutter-apk/app-release.apk`
- `Desktop/Lumo_V3_[timestamp].apk`

---

### 2. **Quick Build** (Batch)
**Dosya:** `quick_build.bat`  
**Kullanım:** Çift tıkla

**Adımlar:**
1. ✅ Dependencies
2. ✅ Kod analizi
3. ✅ APK build
4. ✅ Masaüstüne kopyalama

**Avantajlar:**
- En hızlı build yöntemi
- Çift tıkla çalışır
- Minimum adım

---

### 3. **Test Pipeline** (PowerShell)
**Dosya:** `test_pipeline.ps1`  
**Kullanım:** Sağ tık → "Run with PowerShell"

**Adımlar:**
1. ✅ Dependencies
2. ✅ Kod analizi
3. ✅ Format kontrolü
4. ✅ Test execution
5. ✅ Coverage raporu

**Çıktı:**
- Test sonuçları
- `coverage/lcov.info` (coverage raporu)

---

### 4. **GitHub Actions CI/CD**
**Dosya:** `github_actions_template.yml`  
**Kullanım:** `.github/workflows/build.yml` olarak kopyala

**Özellikler:**
- Otomatik build (her push'ta)
- Test execution
- Coverage tracking
- APK artifact upload
- Release automation

---

## 📝 Kullanım Kılavuzu

### Windows'ta Hızlı Build

**Yöntem 1: Batch Script (En Kolay)**
```
1. quick_build.bat dosyasına çift tıkla
2. Bekle
3. Masaüstünde APK'yı bul
```

**Yöntem 2: PowerShell (Detaylı)**
```
1. build_pipeline.ps1'e sağ tık
2. "Run with PowerShell" seç
3. Tüm adımları izle
4. Masaüstünde APK'yı bul
```

**Yöntem 3: Terminal**
```powershell
# PowerShell
.\build_pipeline.ps1

# veya Batch
.\quick_build.bat
```

---

### Sadece Test Çalıştırma

```powershell
.\test_pipeline.ps1
```

---

### Manuel Build (Terminal)

```bash
# Dependencies
flutter pub get

# Analiz
flutter analyze

# Test
flutter test

# Build
flutter build apk --release
```

---

## 🎯 Pipeline Özellikleri

### Otomatik Kontroller

| Kontrol | Build Pipeline | Quick Build | Test Pipeline |
|---------|---------------|-------------|---------------|
| Flutter Doctor | ✅ | ❌ | ❌ |
| Dependencies | ✅ | ✅ | ✅ |
| Clean Build | ✅ | ❌ | ❌ |
| Code Analysis | ✅ | ✅ | ✅ |
| Format Check | ✅ | ❌ | ✅ |
| Tests | ✅ | ❌ | ✅ |
| APK Build | ✅ | ✅ | ❌ |
| Desktop Copy | ✅ | ✅ | ❌ |

---

## 📊 Build Süreleri

| Pipeline | Ortalama Süre | Çıktı |
|----------|---------------|-------|
| Quick Build | ~90s | APK |
| Full Build | ~120s | APK + Raporlar |
| Test Only | ~30s | Test Sonuçları |

---

## 🔧 Sorun Giderme

### PowerShell Script Çalışmıyor

**Hata:** "Scripts are disabled on this system"

**Çözüm:**
```powershell
# PowerShell'i yönetici olarak aç
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Build Başarısız

**Kontrol Listesi:**
1. ✅ Flutter kurulu mu? → `flutter --version`
2. ✅ Dependencies güncel mi? → `flutter pub get`
3. ✅ Android SDK kurulu mu? → `flutter doctor`
4. ✅ Java kurulu mu? → `java --version`

### APK Bulunamıyor

**Konum:**
```
build/app/outputs/flutter-apk/app-release.apk
```

**Alternatif:**
```
build/app/outputs/apk/release/app-release.apk
```

---

## 🚀 Gelişmiş Kullanım

### Farklı Build Tipleri

**Debug Build:**
```bash
flutter build apk --debug
```

**Profile Build:**
```bash
flutter build apk --profile
```

**Split APK (Her mimari için ayrı):**
```bash
flutter build apk --split-per-abi
```

### Build Boyutunu Küçültme

```bash
flutter build apk --release --shrink --obfuscate --split-debug-info=./debug-info
```

### Belirli Mimari için Build

```bash
flutter build apk --target-platform android-arm64
```

---

## 📱 Platform Desteği

| Platform | Durum | Script |
|----------|-------|--------|
| Android APK | ✅ | Tüm script'ler |
| Android AAB | 🔄 | Manuel: `flutter build appbundle` |
| iOS IPA | 🔄 | macOS gerekli |
| Web | 🔄 | Manuel: `flutter build web` |
| Windows | 🔄 | Manuel: `flutter build windows` |

---

## 🎨 Özelleştirme

### Build Pipeline'ı Özelleştirme

`build_pipeline.ps1` dosyasını düzenle:

```powershell
# Örnek: Test adımını atla
# Yorum satırı yap:
# flutter test
```

### APK İsmini Değiştirme

```powershell
# build_pipeline.ps1 içinde:
$desktopApk = "$desktopPath\MyCustomName_$timestamp.apk"
```

---

## 📈 CI/CD Entegrasyonu

### GitHub Actions Kurulumu

1. `.github/workflows` klasörü oluştur
2. `github_actions_template.yml` dosyasını kopyala
3. `build.yml` olarak kaydet
4. Commit & push

### Otomatik Release

Tag oluşturduğunda otomatik release:

```bash
git tag v3.0.0
git push origin v3.0.0
```

---

## ✅ Kontrol Listesi

Build öncesi kontroller:

- [ ] Flutter güncel (`flutter upgrade`)
- [ ] Dependencies güncel (`flutter pub get`)
- [ ] Kod hatasız (`flutter analyze`)
- [ ] Testler geçiyor (`flutter test`)
- [ ] Format uygun (`dart format .`)

---

## 🎯 Sonuç

Lumo V3 için tam otomatik build pipeline'ı hazır!

**Hızlı Başlangıç:**
1. `quick_build.bat` dosyasına çift tıkla
2. Bekle
3. Masaüstünde APK'yı bul
4. Test et!

**Sorular?**
- Pipeline hataları için: `build_pipeline.ps1` loglarını kontrol et
- Test hataları için: `test_pipeline.ps1` çalıştır
- Genel sorunlar için: `flutter doctor -v`

---

**Hazırlayan:** AI Development Team  
**Tarih:** 22 Aralık 2025  
**Versiyon:** 1.0
