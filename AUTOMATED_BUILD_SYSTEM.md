# Automated Build System

This project supports automated building for Android and iOS using scripts.

## Scripts Location
All build scripts are located in the `scripts/` directory or root.

## 1. Environment Setup
Ensure you have the following installed:
- Flutter SDK (Latest Stable)
- Java 17 (JDK) for Android
- Xcode 15+ (for iOS, macOS only)
- PowerShell (Windows) or Bash (Mac/Linux)

## 2. One-Click Build
Run `ONE_CLICK_BUILD.bat` (Windows) to automatically:
1. Clean project (`flutter clean`)
2. Get dependencies (`flutter pub get`)
3. Generate codes (`build_runner`)
4. Build APK (`flutter build apk`)

## 3. Manual Build Commands

### Android
```bash
flutter build apk --release
# OR for App Bundle (Play Store)
flutter build appbundle --release
```

### iOS (macOS only)
```bash
flutter build ipa --release
```

## 4. CI/CD Integration
This project is CI-ready. 
- **Github Actions**: See `.github/workflows/main.yml` (if created)
- **Codemagic**: Uses standard `flutter build` commands.

## 5. Troubleshooting
- **Keystore Missing**: Ensure `key.properties` and `upload-keystore.jks` are present in `android/`.
- **Version Code**: Update `pubspec.yaml` version before every store release (e.g. `1.0.0+2`).
