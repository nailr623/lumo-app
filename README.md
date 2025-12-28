# 🌟 Lumo Chat - Freedom-First Social Platform

<div align="center">

![Lumo Logo](https://via.placeholder.com/150/4A90E2/FFFFFF?text=LUMO)

**Cross-platform social media app with AI-powered features, end-to-end encryption, and offline-first architecture.**

[![Flutter Version](https://img.shields.io/badge/Flutter-3.10.4+-02569B?logo=flutter)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![CI/CD](https://img.shields.io/badge/CI/CD-GitHub_Actions-2088FF?logo=github-actions)](github/workflows/ci.yml)
[![Platform](https://img.shields.io/badge/Platform-Android%20|%20iOS%20|%20Web%20|%20Windows-lightgrey.svg)]()

[Features](#-features) • [Screenshots](#-screenshots) • [Installation](#-installation) • [Architecture](#-architecture) • [Contributing](#-contributing)

</div>

---

## ✨ Features

### 🔐 **Authentication & Security**
- ✅ Real Appwrite authentication with persistent sessions
- ✅ Email/password registration and login
- ✅ Password recovery via email  
- ✅ Secure token storage with `flutter_secure_storage`
- ✅ End-to-end encryption (coming soon)

###  💬 **Messaging & Communication**
- ✅ Real-time chat with offline support
- ✅ Video & voice calls (WebRTC)
- ✅ Group conversations
- ✅ Message encryption
- ✅ Typing indicators & read receipts

### 🤖 **AI Studio (On-Device + Hybrid Cloud)**
- ✅ **Text Generation** - Llama & Phi-3 Models (GGUF format)
- ✅ **Image Generation** - Pollinations AI (Online) & Stable Diffusion (Future Local)
- ✅ **Video & Music** - Cloud-assisted generation
- ✅ **Device Performance Classing** - Auto-selects model size (Small/Mid/Large) based on device RAM
- ✅ **Offline-First** - Local LLM inference via `llama.cpp`

### 🎭 **Matching & Discovery**
- ✅ Swipe-based matching
- ✅ Profile customization
- ✅ Interest-based recommendations
- ✅ Location-based discovery

### 🌍 **Localization**
- ✅ **English (EN)** - Full support
- ✅ **Turkish (TR)** - Full support
- ✅ Dynamic language switching

### 📱 **Cross-Platform**
- ✅ **Android** - Minimum SDK 21
- ✅ **iOS** - iOS 12+
- ✅ **Web** - Progressive Web App (PWA) (Beta)
- ✅ **Windows** - Desktop application (Beta)

### 🌐 **Offline-First Architecture**
- ✅ Works without internet connection
- ✅ Local database (Hive) with automatic sync
- ✅ On-device AI processing (GGUF)
- ✅ Queue-based sync engine

---

## 📸 Screenshots

> **Note**: Add screenshots of your app here

```
| Login Screen | Dashboard Hub | AI Studio | Video Call |
|--------------|---------------|-----------|------------|
| ![Login](screenshots/login.png) | ![Home](screenshots/home.png) | ![AI](screenshots/ai.png) | ![Call](screenshots/call.png) |
```

---

## 🚀 Installation

### Prerequisites

- **Flutter SDK**: 3.10.4 or higher
- **Android Studio** or **Xcode**
- **Appwrite** instance (or use Cloud)

### Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/lumo-chat.git
   cd lumo-chat/app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Environment**
   
   Create a `.env` file in the root directory:
   ```env
   APPWRITE_ENDPOINT=https://fra.cloud.appwrite.io/v1
   APPWRITE_PROJECT_ID=YOUR_PROJECT_ID
   APPWRITE_DATABASE_ID=lumo_db
   AI_API_KEY=optional_key
   APPLICATION_ENV=development
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 🏗️ Architecture

Lumo follows **Clean Architecture** principles with **feature-first** organization:

```
lib/
├── core/                      # Core infrastructure
│   ├── ai/                    # Local AI engine (GGUF/Llama)
│   ├── appwrite/              # Backend client
│   ├── config/                # EnvConfig & .env
│   ├── device/                # Device capability detection
│   ├── navigation/            # GoRouter configuration
│   ├── providers/             # State management (Provider)
│   ├── services/              # Business logic services
│   └── theme/                 # Design system
│
├── features/                  # Feature modules
│   ├── auth/                  # Authentication
│   ├── chat/                  # Messaging
│   ├── ai_studio/             # AI Generation
│   ├── profile/               # User profiles
│   ├── dashboard/             # System Diagnostics
│   └── video_chat/            # Video/Voice calls
```

### Key Technologies

| Category | Technology |
|----------|-----------|
| **Framework** | Flutter 3.10.4+ |
| **State Management** | Provider |
| **Navigation** | GoRouter |
| **Backend** | Appwrite |
| **Local DB** | Hive |
| **AI Models** | GGUF (llama.cpp) |
| **Networking** | HTTP, WebSockets |
| **Authentication** | Appwrite Auth |

---

## 🤖 AI Models

### Auto-Download

The application includes a built-in **Model Manager** that automatically downloads the appropriate GGUF model (TinyLlama or Phi-3) based on your device's RAM during the first launch of AI Studio. No manual file placement is required.

---

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run integration tests
flutter test integration_test/
```

---

## 🔨 Building

### Android
```bash
# APK (Debug)
flutter build apk --debug

# APK (Release)
flutter build apk --release

# App Bundle
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

### Windows
```bash
flutter build windows --release
```

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use `dart format` before committing
- Run `flutter analyze` to check for issues

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👥 Authors

- **Your Name** - *Initial work* - [@yourusername](https://github.com/yourusername)

---

## 🙏 Acknowledgments

- [Flutter](https://flutter.dev) - UI framework
- [Appwrite](https://appwrite.io) - Backend platform
- [TensorFlow Lite](https://www.tensorflow.org/lite) - On-device AI
- [Material Design](https://material.io/design) - Design system

---

## 📞 Support

Need help? Reach out!

- **Email**: support@lumo.app
- **Discord**: [Join our community](https://discord.gg/lumo)
- **Issues**: [GitHub Issues](https://github.com/yourusername/lumo-chat/issues)
- **Documentation**: [Wiki](https://github.com/yourusername/lumo-chat/wiki)

---

<div align="center">

**⭐ Star this repo if you find it useful! ⭐**

Made with ❤️ by the Lumo Team

</div>
