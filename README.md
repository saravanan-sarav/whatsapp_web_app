# WhatsApp Web Mobile

A premium, native-like WhatsApp Web wrapper for Android, optimized for a stable and fluid desktop-on-mobile experience.

## ✨ Features

- **🚀 Desktop Experience on Mobile**: Automatically forces the WhatsApp Web desktop interface using custom User-Agents and Viewport configurations.
- **🔒 Horizontal Scroll Lock**: Prevent annoying horizontal jitter and accidental "swipe-to-back" gestures with a dedicated scroll lock toggle.
- **⌨️ Smart Keyboard Control**: Toggle keyboard visibility on demand to prevent accidental input while viewing chats.
- **🌍 Language Localization**: Forcibly defaults the interface to English (US) for consistency, regardless of device settings.
- **⚡ Performance Optimized**: Minimalist BLoC-based state management for a snappy and responsive UI.
- **🔄 Quick Refresh**: Integrated refresh controls to quickly reload the session without leaving the app.

## 🛠️ Technical Stack

- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [flutter_bloc](https://pub.dev/packages/flutter_bloc)
- **Engine**: [webview_flutter](https://pub.dev/packages/webview_flutter)
- **Design**: Material 3

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (v3.10.3 or higher)
- Android Studio / VS Code
- Android Device or Emulator (API 21+)

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/whatsapp_web_app.git
   cd whatsapp_web_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

## 📦 Building for Production

To generate a release APK:

```bash
flutter build apk --release
```

The APK will be located at `build/app/outputs/flutter-apk/app-release.apk`.

## 🤝 Contributing

Contributions are welcome! If you find a bug or have a feature suggestion, please open an issue or submit a pull request.

## 📄 License

This project is for educational purposes only. WhatsApp is a registered trademark of Meta Platforms, Inc.
