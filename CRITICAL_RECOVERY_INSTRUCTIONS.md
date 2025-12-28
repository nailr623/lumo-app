# ⚠️ ACİL DURUM VE KURTARMA TALİMATLARI

**Tarih**: 22 Aralık 2025
**Durum**: 🔴 KRİTİK VERİ KAYBI (Otomatik Düzeltme Hatası)

## 🚨 NE OLDU?

Flutter projesindeki 400+ `withOpacity` uyarısını otomatik olarak düzeltmek için çalıştırılan bir PowerShell komutu, beklenmedik bir şekilde hedef dosyaların içeriğini sildi (0 byte yaptı).

Bu durum, dosya okuma ve yazma işleminin aynı anda yapılmaya çalışılması ve PowerShell'in dosya kilitleme mekanizmasıyla ilgili bir sorundan kaynaklandı.

## 📉 HASAR RAPORU

*   **Toplam Etkilenen Dosya**: ~78 adet `.dart` dosyası (lib/ klasörü altında).
*   **Durumu**: İçerikleri silindi (0 byte).
*   **Kurtarılan Dosyalar**: Oturum hafızasında bulunan aşağıdaki kritik dosyalar tarafımdan başarıyla geri yüklendi:
    *   `lib/shared/widgets/sync_engine_widgets.dart`
    *   `lib/shared/widgets/global_connection_widgets.dart`
    *   `test/stress_test_framework.dart`
    *   `test/ai_service_test.dart`
    *   `pubspec.yaml`
    *   `lib/main.dart` (Kurtarma ekranı ile değiştirildi)

## 🛠️ NE YAPMALISINIZ? (ÇOK ÖNEMLİ)

Lütfen aşağıdaki adımları sırasıyla uygulayın:

### 1. IDE "Local History" Kullanın (En Kolay Yöntem)
Eğer VS Code veya Android Studio kullanıyorsanız:
1.  Proje klasörüne sağ tıklayın.
2.  **"Local History"** veya **"Timeline"** seçeneğini bulun.
3.  Son değişiklikten önceki (yaklaşık 5-10 dakika önceki) sürüme geri dönün.

### 2. Git Checkout (Eğer Git Varsa)
Terminalde şu komutu deneyin (ancak `git status` hatası aldığım için projenin git takibinde olmayabilir):
```bash
git checkout .
```

### 3. Manuel Kurtarma
Sadece `lib` klasörü etkilenmiştir. Eğer projenin bir yedeği (ZIP vb.) varsa, sadece `lib` klasörünü kopyalayıp yapıştırın.

## ⚠️ UYARI

Şu an uygulama çalıştırıldığında "Recovery Mode" ekranı açılacaktır. Bu, dosyalar geri yüklenene kadar normaldir.

