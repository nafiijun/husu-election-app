# HUSU Election App - Flutter Mobile Application

Official mobile app for Haramaya University Students' Union elections.

## 🎯 Features

- 🔐 Secure authentication with Firebase
- 🗳️ Real-time voting system
- 📊 Live election results
- 👥 Nominee profiles
- 🎨 Premium dark theme
- ✅ One vote per user enforcement

## 📱 Platform Support

- ✅ Android (API 21+)
- ✅ iOS (12.0+)
- ✅ Web

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.0+
- Android Studio / Xcode
- Firebase account

### Installation

```bash
# Clone the repository
git clone https://github.com/athronos21/husu_election_app.git
cd husu_election_app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Firebase Setup

1. **Android:**
   - Add Android app in Firebase Console
   - Package: `com.haramaya.union.husu_election_app`
   - Download `google-services.json` → `android/app/`
   - Update `lib/firebase_options.dart`

2. **iOS:**
   - Add iOS app in Firebase Console
   - Bundle ID: `com.haramaya.union.husuElectionApp`
   - Download `GoogleService-Info.plist` → `ios/Runner/`
   - Update `lib/firebase_options.dart`

## 🏗️ Build

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

## 📚 Documentation

See [FLUTTER_APP_COMPLETE.md](FLUTTER_APP_COMPLETE.md) for complete documentation.

## 🔐 Security

- One vote per user per election
- Immutable votes after submission
- Role-based access control
- Firebase Security Rules

## 📄 License

© 2024 Haramaya University Students' Union

---

Built with ❤️ for HUSU | Flutter + Firebase
