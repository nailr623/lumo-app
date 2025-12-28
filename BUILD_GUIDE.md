# 🚀 LUMO - Production Build Guide

**Last Updated:** December 27, 2025  
**Status:** ✅ Production Ready

---

## 📋 Pre-Build Checklist

### 1. Environment Setup
- [ ] `.env` file configured with production values
- [ ] Appwrite project created and configured
- [ ] API keys secured (not in code)
- [ ] Flutter SDK 3.10.4+ installed
- [ ] Android SDK configured (if building for Android)
- [ ] Xcode configured (if building for iOS)

### 2. Code Quality
```bash
# Run analysis
flutter analyze

# Format code
dart format .

# Run tests
flutter test

# Check for outdated packages
flutter pub outdated
```

### 3. Version Update
Update version in `pubspec.yaml`:
```yaml
version: 2.0.0+4  # Format: MAJOR.MINOR.PATCH+BUILD_NUMBER
```

---

## 🔧 Build Commands

### Android APK (Debug)
```bash
flutter build apk --debug
```
**Output:** `build/app/outputs/flutter-apk/app-debug.apk`

### Android APK (Release)
```bash
flutter build apk --release --shrink --split-per-abi
```
**Output:** 
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk` (64-bit ARM)
- `app-x86_64-release.apk` (64-bit Intel)

**Benefits of split APKs:**
- Smaller file size (~20-30 MB each vs 50+ MB universal)
- Faster downloads
- Better Play Store optimization

### Android App Bundle (Recommended for Play Store)
```bash
flutter build appbundle --release
```
**Output:** `build/app/outputs/bundle/release/app-release.aab`

**Why AAB?**
- Google Play's preferred format
- Automatic APK generation for each device
- Smaller downloads for users
- Required for apps >150 MB

### iOS (Release)
```bash
flutter build ios --release
```
**Note:** Requires macOS and Xcode

### Web (Release)
```bash
flutter build web --release --web-renderer canvaskit
```
**Output:** `build/web/`

### Windows (Release)
```bash
flutter build windows --release
```
**Output:** `build/windows/runner/Release/`

---

## 🔐 Code Signing

### Android
1. **Create keystore** (first time only):
```bash
keytool -genkey -v -keystore lumo-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias lumo
```

2. **Create `key.properties`** in `android/`:
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=lumo
storeFile=../lumo-release-key.jks
```

3. **Update `android/app/build.gradle`**:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### iOS
1. Open Xcode: `open ios/Runner.xcworkspace`
2. Select Runner > Signing & Capabilities
3. Select your Team
4. Xcode will auto-generate provisioning profiles

---

## 📦 Build Optimization

### Reduce APK Size
```bash
# Enable R8 (already enabled by default)
# In android/gradle.properties:
android.enableR8=true

# Remove unused resources
flutter build apk --release --shrink

# Analyze APK size
flutter build apk --release --analyze-size
```

### Performance Optimization
```bash
# Enable Dart obfuscation (makes reverse engineering harder)
flutter build apk --release --obfuscate --split-debug-info=build/debug-info

# Profile mode (for testing performance)
flutter build apk --profile
```

---

## 🧪 Testing Builds

### Test APK on Device
```bash
# Install debug APK
flutter install

# Install release APK
adb install build/app/outputs/flutter-apk/app-release.apk

# View logs
adb logcat | grep flutter
```

### Test App Bundle
1. Upload to Play Console Internal Testing
2. Download from Play Store
3. Test on real devices

---

## 📱 Store Submission

### Google Play Store

#### 1. Prepare Assets
- [ ] App icon (512x512 PNG)
- [ ] Feature graphic (1024x500 PNG)
- [ ] Screenshots (at least 2, max 8)
  - Phone: 16:9 or 9:16 ratio
  - Tablet: 16:9 or 9:16 ratio
- [ ] Promo video (optional, YouTube link)

#### 2. Store Listing
- [ ] App title (max 50 characters)
- [ ] Short description (max 80 characters)
- [ ] Full description (max 4000 characters)
- [ ] Category (Social)
- [ ] Content rating (IARC questionnaire)
- [ ] Privacy policy URL
- [ ] Contact email

#### 3. App Content
- [ ] Data safety form
  - What data is collected
  - How data is used
  - Security practices
- [ ] Target audience
- [ ] News apps declaration (if applicable)

#### 4. Release
```bash
# Build AAB
flutter build appbundle --release

# Upload to Play Console
# Go to: Play Console > Production > Create new release
# Upload: build/app/outputs/bundle/release/app-release.aab
```

### Apple App Store

#### 1. Prepare Assets
- [ ] App icon (1024x1024 PNG, no alpha)
- [ ] Screenshots for all devices:
  - iPhone 6.7" (1290x2796)
  - iPhone 6.5" (1242x2688)
  - iPhone 5.5" (1242x2208)
  - iPad Pro 12.9" (2048x2732)

#### 2. App Store Connect
- [ ] Create app in App Store Connect
- [ ] Fill app information
- [ ] Privacy policy URL
- [ ] Support URL
- [ ] Marketing URL (optional)

#### 3. Build & Upload
```bash
# Build iOS
flutter build ios --release

# Open Xcode
open ios/Runner.xcworkspace

# Archive: Product > Archive
# Upload: Window > Organizer > Upload to App Store
```

#### 4. TestFlight (Beta)
- Upload build
- Add internal testers
- Add external testers (requires review)

---

## 🔄 CI/CD Setup (Optional)

### GitHub Actions

Create `.github/workflows/build.yml`:
```yaml
name: Build & Release

on:
  push:
    tags:
      - 'v*'

jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.4'
      - run: flutter pub get
      - run: flutter test
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v3
        with:
          name: android-apk
          path: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📊 Post-Release Monitoring

### 1. Crash Reporting
- Monitor Firebase Crashlytics
- Check error rates
- Fix critical crashes ASAP

### 2. Analytics
- Track user engagement
- Monitor feature usage
- Identify bottlenecks

### 3. User Feedback
- Read Play Store reviews
- Respond to user issues
- Plan updates based on feedback

### 4. Performance
- Monitor app startup time
- Check memory usage
- Optimize slow screens

---

## 🐛 Troubleshooting

### Build Fails
```bash
# Clean build
flutter clean
flutter pub get
flutter build apk --release
```

### Gradle Issues
```bash
cd android
./gradlew clean
cd ..
flutter build apk --release
```

### iOS Build Issues
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter build ios --release
```

### APK Too Large
- Use `--split-per-abi`
- Remove unused assets
- Compress images
- Use vector graphics (SVG)

---

## 📝 Release Checklist

- [ ] Version number updated
- [ ] Changelog written
- [ ] All tests passing
- [ ] No critical bugs
- [ ] Privacy policy updated
- [ ] Terms of service updated
- [ ] Store assets prepared
- [ ] Build signed
- [ ] Tested on real devices
- [ ] Submitted to stores
- [ ] Monitoring configured
- [ ] Support channels ready

---

## 🎉 Success!

Your app is now ready for production! 🚀

**Next Steps:**
1. Monitor crash reports
2. Respond to user feedback
3. Plan next update
4. Celebrate! 🎊

---

**Need Help?**
- Flutter Docs: https://docs.flutter.dev
- Play Console: https://play.google.com/console
- App Store Connect: https://appstoreconnect.apple.com
