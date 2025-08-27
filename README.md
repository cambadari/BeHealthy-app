# BeHealthy App 🏃‍♂️💚

A comprehensive health and fitness tracking application built with Flutter and Firebase, featuring social authentication, step tracking, coach integration, and offline sync capabilities.

## ✨ Features

### 🔐 Authentication
- **Social Login**: Google, Apple, and Facebook Sign-In
- **Firebase Auth**: Secure user authentication and management
- **User Profiles**: Complete profile management with health preferences

### 📊 Health Tracking
- **Step Counter**: Google Fit (Android) and Apple HealthKit (iOS) integration
- **Real-time Sync**: Automatic step data synchronization to Firestore
- **Offline Support**: Data collection and sync when back online
- **Health Metrics**: Weight, blood pressure, sleep, water intake, mood tracking

### 👨‍⚕️ Coach System
- **Coach Discovery**: Browse and connect with verified health coaches
- **Data Sharing**: Automatic sharing of health data with linked coaches
- **Coach Dashboard**: Comprehensive client progress tracking
- **Privacy Controls**: Granular data sharing permissions

### 📱 Modern UI/UX
- **Material Design**: Clean, intuitive interface
- **Dark/Light Theme**: Adaptive theming support
- **Responsive Layout**: Works on phones and tablets
- **Accessibility**: Full accessibility support

### 🔄 Offline & Sync
- **Offline First**: Continue tracking even without internet
- **Auto Sync**: Automatic data synchronization when online
- **Conflict Resolution**: Smart handling of data conflicts
- **Background Sync**: Periodic sync in background

## 🛠 Tech Stack

- **Frontend**: Flutter 3.35.1+ (Dart 3.9.0+)
- **Backend**: Firebase (Auth, Firestore, Cloud Messaging)
- **Health APIs**: Google Fit, Apple HealthKit
- **Charts**: FL Chart for data visualization
- **State Management**: Riverpod
- **Local Storage**: SharedPreferences, Hive
- **Networking**: HTTP, Connectivity Plus
- **Authentication**: Firebase Auth with social providers

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.35.1+
- Dart SDK 3.9.0+
- Android Studio / Xcode
- Firebase project
- Google Cloud Console project (for OAuth)

### Installation

1. **Clone the repository**:
```bash
git clone https://github.com/cambadari/BeHealthy-app.git
cd behealthy_app
```

2. **Install dependencies**:
```bash
flutter pub get
```

3. **Configure Firebase**:
   - Add `google-services.json` to `android/app/`
   - Add `GoogleService-Info.plist` to `ios/Runner/`
   - Update OAuth client IDs in configuration files

4. **Generate SHA-1 fingerprint** (for Google Sign-In):
```bash
./get_sha1.sh
```

5. **Run the app**:
```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/           # App constants and configuration
│   ├── services/           # Core services (Firebase, Health, Coach, etc.)
│   └── utils/              # Utility functions and helpers
├── features/
│   ├── auth/               # Authentication screens and logic
│   │   ├── presentation/   # Login, signup, forgot password screens
│   │   └── providers/      # Auth state management
│   ├── dashboard/          # Main dashboard and home screen
│   ├── step_counter/       # Step tracking functionality
│   ├── coach/              # Coach system (find, connect, dashboard)
│   ├── health_coach/       # Health coach messaging and interaction
│   └── profile/            # User profile management
├── shared/
│   ├── models/             # Data models (User, Health, Coach, etc.)
│   ├── widgets/            # Reusable UI components
│   └── themes/             # App theming and styling
└── main.dart               # App entry point
```

## 🔧 Configuration

### Firebase Setup

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication with Google, Apple, and Facebook providers
3. Set up Firestore database with security rules
4. Download configuration files and add to your project

### OAuth Setup

#### Google Sign-In
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create OAuth 2.0 Client IDs for Android, iOS, and Web
3. Add SHA-1 fingerprint for Android
4. Update configuration files with client IDs

#### Facebook Login
1. Create app at [Facebook Developers](https://developers.facebook.com/)
2. Configure Android and iOS platforms
3. Add App ID and App Secret to configuration

#### Apple Sign-In
1. Configure in [Apple Developer Console](https://developer.apple.com/)
2. Create Service ID for web authentication
3. Add Sign In with Apple capability in Xcode

## 📚 Documentation

- [Social Authentication Setup](SOCIAL_AUTH_SETUP.md)
- [SHA-1 Fingerprint Guide](SHA1_FINGERPRINT_GUIDE.md)
- [Quick Setup Guide](QUICK_SHA1_SETUP.md)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- Google Fit and Apple HealthKit for health data APIs
- FL Chart for beautiful data visualizations

---

Made with ❤️ by the BeHealthy team
