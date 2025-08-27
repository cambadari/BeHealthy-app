# Social Authentication Setup Guide

## Overview
Your beHealthy app now supports social authentication with:
- ✅ Google Sign-In
- ✅ Facebook Login
- ✅ Apple Sign-In (iOS/macOS only)

## Current Implementation Status
- ✅ Dependencies installed
- ✅ Service classes created
- ✅ UI components added to login/signup screens
- ✅ Basic configuration files created
- ⚠️ Requires actual OAuth credentials from providers

## Setup Instructions

### 1. Google Sign-In Setup

#### Firebase Console:
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `behealthy-78381`
3. Go to Authentication > Sign-in method
4. Enable Google sign-in provider
5. Add your support email

#### Google Cloud Console:
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project
3. Go to APIs & Services > Credentials
4. Create OAuth 2.0 Client IDs:
   - **Android**: Package name `com.aicodewise.behealthy`
   - **iOS**: Bundle ID `com.aicodewise.BeHealthy`
   - **Web**: For Firebase Auth

#### Update Configuration:
Replace placeholder client IDs in:
- `android/app/google-services.json` (line 17)
- `ios/Runner/GoogleService-Info.plist` (lines 29-31)
- `ios/Runner/Info.plist` (line 82)

### 2. Facebook Login Setup

#### Facebook Developers:
1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Create a new app or use existing
3. Add Facebook Login product
4. Configure platforms:
   - **Android**: Package name `com.aicodewise.behealthy`
   - **iOS**: Bundle ID `com.aicodewise.BeHealthy`

#### Firebase Console:
1. Go to Authentication > Sign-in method
2. Enable Facebook provider
3. Add your Facebook App ID and App Secret

#### Update Configuration:
Replace placeholder values in `ios/Runner/Info.plist`:
- `FacebookAppID` (line 98)
- `FacebookClientToken` (line 100)
- URL scheme `fb123456789012345` (line 89)

### 3. Apple Sign-In Setup

#### Apple Developer:
1. Go to [Apple Developer](https://developer.apple.com/)
2. Go to Certificates, Identifiers & Profiles
3. Create/update App ID with Sign In with Apple capability
4. Create Service ID for web authentication

#### Firebase Console:
1. Go to Authentication > Sign-in method
2. Enable Apple provider
3. Configure OAuth redirect URL

#### Xcode Configuration:
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target
3. Go to Signing & Capabilities
4. Add "Sign In with Apple" capability

### 4. Android Manifest Updates

The following permissions are already added to `android/app/src/main/AndroidManifest.xml`:
- Internet access
- Network state access

### 5. Testing Social Authentication

#### Test Google Sign-In:
```dart
final userCredential = await SocialAuthService().signInWithGoogle();
```

#### Test Facebook Login:
```dart
final userCredential = await SocialAuthService().signInWithFacebook();
```

#### Test Apple Sign-In:
```dart
final userCredential = await SocialAuthService().signInWithApple();
```

## Security Considerations

### 1. OAuth Client IDs
- Never commit real client IDs to public repositories
- Use different client IDs for development and production
- Store sensitive keys in environment variables

### 2. Firebase Security Rules
Update Firestore rules to handle social authentication:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == userId;
    }
  }
}
```

### 3. User Data Handling
- Social providers may provide limited user information
- Handle cases where email/name might be null
- Implement proper error handling for authentication failures

## Troubleshooting

### Common Issues:

1. **Google Sign-In fails**:
   - Check SHA-1 fingerprint in Firebase Console
   - Verify package name matches exactly
   - Ensure Google Sign-In is enabled in Firebase

2. **Facebook Login fails**:
   - Verify Facebook App ID and secret
   - Check URL schemes in Info.plist
   - Ensure Facebook Login is configured for your platforms

3. **Apple Sign-In fails**:
   - Verify Apple Developer account setup
   - Check Service ID configuration
   - Ensure capability is added in Xcode

4. **iOS Build Issues**:
   - Clean build folder: `flutter clean`
   - Delete Podfile.lock and run `pod install`
   - Check iOS deployment target (minimum iOS 11.0)

### Debug Mode:
Enable debug logging in your app:

```dart
// Add to main.dart
import 'package:flutter/foundation.dart';

void main() {
  if (kDebugMode) {
    print('Debug mode enabled');
  }
  // ... rest of main
}
```

## Production Checklist

Before releasing to production:

- [ ] Replace all placeholder OAuth credentials
- [ ] Test on physical devices (not just simulators)
- [ ] Verify privacy policy includes social login data usage
- [ ] Test account linking/unlinking functionality
- [ ] Implement proper error handling and user feedback
- [ ] Test sign-out from all providers
- [ ] Verify Firebase security rules are production-ready

## Support Resources

- [Firebase Auth Documentation](https://firebase.google.com/docs/auth)
- [Google Sign-In for Flutter](https://pub.dev/packages/google_sign_in)
- [Facebook Login for Flutter](https://pub.dev/packages/flutter_facebook_auth)
- [Sign in with Apple for Flutter](https://pub.dev/packages/sign_in_with_apple)
