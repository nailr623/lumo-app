# LUMO CORE STYLE GUIDE

## 1. MİMARİ YAPI (ARCHITECTURE)
- **lib/core**: Uygulamanın beyni (Config, Services, Providers, Theme).
- **lib/features**: Ekranlar ve işlevsel modüller (Hub, Chat, Studio).
- **lib/state**: Global `LumoState` ve `Result` sarmalayıcıları.

## 2. KODLAMA KURALLARI (CODING RULES)
- **İsimlendirme**: Sınıf isimleri `PascalCase`, değişkenler `camelCase`, sabitler `kConstantName`.
- **Async/Await**: Tüm API çağrıları `try-catch` içinde yapılmalı ve `LumoState.error` ile dönmelidir.
- **Provider**: State değiştiğinde mutlaka `notifyListeners()` çağrılmalıdır.

## 3. UI STANDARTLARI (UI STANDARDS)
- **Renkler**: Her zaman `LumoColors` kullanılmalı. Inline renklerden kaçınılmalı.
- **Responsive**: `LayoutBuilder` veya `MediaQuery` ile farklı ekran boyutları desteklenmeli.
- **Animasyonlar**: Kritik geçişlerde `flutter_animate` kullanılmalı.

## 4. LOCALIZATION
- Yeni metinler mutlaka `app_en.arb` ve `app_tr.arb` dosyalarına eklenmelidir.
- Kod içinde `AppLocalizations.of(context)!.key` formatı kullanılmalıdır.
