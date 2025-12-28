# LUMO V2 - Gerçek Hayata Geçiş Eksiklik Raporu ve Yol Haritası

Aşağıdaki liste, uygulamanın kod olarak derlenmesine rağmen *gerçek hayatta* (kullanıcının telefonunda) eksik veya hatalı olan noktaları ve çözüm adımlarını içerir.

## 🚨 1. Çalışmayan / Kodda Eksik Olan Dosyalar (Bloklayıcılar)

Bu dosyalar şu an kod tabanında var olsa bile içleri boştur, sahte veri döner veya native tarafla bağlantısızdır.

### 🔴 Native Yapay Zeka (AI) Köprüsü
*   **Dosya:** `android/app/src/main/kotlin/com/example/app/MainActivity.kt`
*   **Durum:** **SAHTE (Mock).**
    *   Sadece `Thread.sleep(1500)` yaparak AI çalışıyormuş gibi bekletiyor.
    *   Gerçek bir GGUF/ONNX modelini belleğe yükleyen C++ kütüphanesi (örn. `llama.cpp` bindings) KODDA YOK.
*   **Çözüm:** `flutter_llama` veya benzeri bir native plugin entegre edilmeli ve bu dosya `MethodChannel` üzerinden o kütüphaneye emir yollamalı.

### 🔴 Model İndirme Servisi
*   **Dosya:** `lib/services/ai/model_manager_service.dart` (Henüz yok)
*   **Durum:** **YOK.**
    *   Uygulama açılır açılmaz çalışacak bir model dosyası (`.gguf`) arıyor ama bu dosyayı internetten indirecek bir servis yazılmadı.
    *   Kullanıcı uygulamayı açtığında AI çalışmayacak çünkü model dosyası telefonda yok.
*   **Çözüm:** Uygulama ilk açıldığında 1.5GB'lık modeli Wi-Fi üzerinden indiren, ilerleme çubuğu gösteren ve indirme koparsa devam ettiren bir servis yazılmalı.

### 🔴 Acil Durum Protokolü (SOS)
*   **Dosya:** `lib/features/emergency/services/nearby_service.dart`
*   **Durum:** **PROTOKOL EKSİK.**
    *   Cihazlar `nearby_connections` ile birbirini buluyor ama "Merhaba" dedikten sonra ne yapacağını bilmiyor.
    *   Sesli arama veya mesajlaşma için verinin nasıl paketleneceği (JSON formatı vb.) tanımlanmamış.
*   **Çözüm:** Byte verilerini "Ses Paketi", "Yazı Mesajı", "Konum Bilgisi" olarak ayrıştıran bir Veri Protokolü (Protocol Buffer veya JSON) eklenmeli.

---

## 🛠️ 2. Yapılandırma ve Entegrasyon Eksikleri

Uygulamanın Play Store'a atılmadan önce kesinlikle düzeltilmesi gereken ayarlar.

### 🤖 Android Yapılandırması
*   **Eksik:** `AndroidManifest.xml` içinde AI modellerini çalıştırmak için gereken `largeHeap="true"` ayarı muhtemelen eksik. 4GB RAM'i verimli kullanmak için Native kütüphane yolları (JNI LIBS) tanımlanmalı.
*   **Eksik:** `keep.xml` veya Proguard kuralları. Flutter release modda native AI fonksiyonlarını (C++) silmemeli (obfuscate etmemeli).

### ☁️ Appwrite (Backend) Entegrasyonu
*   **Durum:** Kodda `AppwriteService` var ama proje ID'leri ve Endpoint'ler `.env` dosyasından veya sabitlerden okunuyor mu?
*   **Risk:** Uygulama release edildiğinde "localhost" veya test sunucusuna bağlanmaya çalışırsa kimse kullanamaz.
*   **Çözüm:** Production ortamı için ayrı bir `.env.prod` dosyası oluşturulmalı ve endpoint'ler doğrulanmalı.

### 🌍 Dil ve Çeviri
*   **Durum:** `l10n` yapısı kurulu ama ARB dosyalarında (Türkçe/İngilizce) AI veya Acil Durum ile ilgili yeni eklenen terimlerin karşılığı eksik olabilir.
*   **Çözüm:** Tüm yeni özellikler (SOS, AI Studio) için çeviri anahtarlarının `app_en.arb` ve `app_tr.arb` dosyalarında olduğu doğrulanmalı.

---

## 🧪 3. Test ve Performans Eksikleri

### 🔋 Pil ve Isınma Testi
*   **Risk:** Lokal AI (Germal 2B), işlemciyi %100 kullanır. Bu, telefonu 5 dakikada aşırı ısıtabilir.
*   **Eksik:** Isı sensörü okuma ve "Telefon çok ısındı, AI soğuyana kadar durduruldu" uyarısı veren bir koruma mekanizması yok.

### 📉 Bellek Sızıntısı (Memory Leak)
*   **Risk:** Kullanıcı bir AI sohbetinden çıkıp diğerine girdiğinde, eski model RAM'den silinmezse (dispose edilmezse) uygulama "Out of Memory" hatasıyla çöker.
*   **Çözüm:** `LocalAIService` içindeki `unloadModel` fonksiyonunun gerçekten belleği boşalttığından emin olunmalı.

---

## 📋 Özet: Tamamlama Listesi (Checklist)

1.  [ ] **Model Manager Yaz:** HuggingFace'den model indiren servisi kodla.
2.  [ ] **Native Bridge Bağla:** `MainActivity.kt` içindeki sahte kodu sil, gerçek `llama.cpp` kütüphanesini projeye ekle.
3.  [ ] **Protokol Tanımla:** Acil durum mesajlaşması için JSON/Binary protokolünü `nearby_service.dart` içine ekle.
4.  [ ] **Proguard Ayarla:** Release build alınırken native kütüphanelerin silinmesini engelle.
5.  [ ] **Isı Koruması Ekle:** `battery_plus` ile pil sıcaklığını ve seviyesini kontrol eden mantığı ekle.

Bu adımlar tamamlanmadan uygulama sadece "görüntüden ibaret" kalır. Gerçek bir ürün olması için Native AI ve Veri Yönetimi altyapısının bitirilmesi şarttır.
