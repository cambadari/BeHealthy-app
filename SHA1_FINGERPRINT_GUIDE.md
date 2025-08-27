# SHA-1 Fingerprint Generation Guide for Google Sign-In

## Overview
To enable Google Sign-In in your beHealthy app, you need to generate SHA-1 fingerprints for your Android app and add them to your Firebase project.

## Current Development Environment Status
Based on `flutter doctor`, you need to set up:
- ❌ Android Studio (required for Android development)
- ❌ Xcode (required for iOS development)
- ❌ Java/keytool (required for SHA-1 generation)

## Method 1: Install Android Studio (Recommended)

### Step 1: Install Android Studio
1. Download from: https://developer.android.com/studio
2. Install Android Studio
3. During setup, install Android SDK and Android SDK Command-line Tools
4. Accept all license agreements

### Step 2: Generate SHA-1 with Android Studio
1. Open Android Studio
2. Open your project: `behealthy_app/android`
3. Click on **Gradle** tab (right side)
4. Navigate to: `android > Tasks > android > signingReport`
5. Double-click `signingReport`
6. Check the **Run** tab for output containing SHA-1

### Step 3: Alternative Gradle Command
```bash
cd behealthy_app/android
./gradlew signingReport
```

## Method 2: Install Java and Use Keytool

### Step 1: Install Java
```bash
# Install Java using Homebrew
brew install openjdk@11

# Add to your shell profile (~/.zshrc or ~/.bash_profile)
export JAVA_HOME=/opt/homebrew/opt/openjdk@11
export PATH="$JAVA_HOME/bin:$PATH"

# Reload your shell
source ~/.zshrc
```

### Step 2: Generate SHA-1 for Debug Keystore
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

### Step 3: Generate SHA-1 for Release Keystore (Production)
```bash
keytool -list -v -keystore /path/to/your/release.keystore -alias your-alias-name
```

## Method 3: Using Flutter Tools (If Available)

### Check if Flutter has Android SDK configured
```bash
flutter doctor -v
flutter config --android-sdk /path/to/android/sdk
```

### Generate using Android SDK tools
```bash
# If Android SDK is installed
$ANDROID_HOME/build-tools/*/aapt dump badging behealthy_app/build/app/outputs/flutter-apk/app-debug.apk
```

## Method 4: Online SHA-1 Generator (Development Only)

For development purposes, you can use online tools:
1. Upload your APK to an online SHA-1 generator
2. **⚠️ WARNING**: Never use this for production/release builds

## What to Do with SHA-1 Fingerprint

### Step 1: Copy the SHA-1 Fingerprint
Look for output like:
```
Certificate fingerprints:
SHA1: A1:B2:C3:D4:E5:F6:G7:H8:I9:J0:K1:L2:M3:N4:O5:P6:Q7:R8:S9:T0
```

### Step 2: Add to Firebase Console
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `behealthy-78381`
3. Go to Project Settings (gear icon)
4. Select your Android app
5. Click "Add fingerprint"
6. Paste your SHA-1 fingerprint
7. Save

### Step 3: Download Updated google-services.json
1. After adding SHA-1, download the updated `google-services.json`
2. Replace the file in `behealthy_app/android/app/google-services.json`

## Troubleshooting

### "Unable to locate Android SDK"
```bash
# Install Android Studio first, then:
flutter config --android-sdk /Users/$(whoami)/Library/Android/sdk
```

### "Unable to locate a Java Runtime"
```bash
# Install Java
brew install openjdk@11
echo 'export PATH="/opt/homebrew/opt/openjdk@11/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### "Keystore not found"
The debug keystore is automatically created when you first build an Android app:
```bash
cd behealthy_app
flutter build apk --debug
```

### "Command not found: keytool"
```bash
# Find Java installation
/usr/libexec/java_home -V

# Add to PATH
export JAVA_HOME=$(/usr/libexec/java_home)
export PATH="$JAVA_HOME/bin:$PATH"
```

## Quick Setup Script

Create and run this script to set up your environment:

```bash
#!/bin/bash
# setup_android_dev.sh

echo "Setting up Android development environment..."

# Install Java
brew install openjdk@11

# Add Java to PATH
echo 'export JAVA_HOME=/opt/homebrew/opt/openjdk@11' >> ~/.zshrc
echo 'export PATH="$JAVA_HOME/bin:$PATH"' >> ~/.zshrc

# Reload shell
source ~/.zshrc

# Check if Android Studio is installed
if [ ! -d "/Applications/Android Studio.app" ]; then
    echo "Please install Android Studio from: https://developer.android.com/studio"
    echo "After installation, run: flutter doctor --android-licenses"
else
    echo "Android Studio found!"
fi

# Generate debug keystore if it doesn't exist
if [ ! -f ~/.android/debug.keystore ]; then
    echo "Generating debug keystore..."
    cd behealthy_app
    flutter build apk --debug
fi

# Generate SHA-1
echo "Generating SHA-1 fingerprint..."
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep SHA1
```

## Next Steps After Getting SHA-1

1. ✅ Add SHA-1 to Firebase Console
2. ✅ Download updated google-services.json
3. ✅ Replace the file in your project
4. ✅ Test Google Sign-In on Android device/emulator
5. ✅ Generate release SHA-1 for production builds

## Production Considerations

### Release Keystore
For production, create a release keystore:
```bash
keytool -genkey -v -keystore release-key.keystore -alias release -keyalg RSA -keysize 2048 -validity 10000
```

### Multiple SHA-1 Fingerprints
Add SHA-1 for:
- Debug builds (development)
- Release builds (production)
- Different developers' machines
- CI/CD build systems

Remember to keep your release keystore secure and backed up!
