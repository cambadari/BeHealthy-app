#!/bin/bash

# SHA-1 Fingerprint Generator for beHealthy App
# This script helps generate SHA-1 fingerprints for Google Sign-In setup

echo "🔐 beHealthy App - SHA-1 Fingerprint Generator"
echo "=============================================="
echo ""

# Check if Java is installed
if command -v java &> /dev/null; then
    echo "✅ Java is installed"
    java -version
    echo ""
else
    echo "❌ Java is not installed"
    echo "Installing Java using Homebrew..."
    if command -v brew &> /dev/null; then
        brew install openjdk@11
        echo 'export JAVA_HOME=/opt/homebrew/opt/openjdk@11' >> ~/.zshrc
        echo 'export PATH="$JAVA_HOME/bin:$PATH"' >> ~/.zshrc
        source ~/.zshrc
    else
        echo "❌ Homebrew is not installed. Please install it first:"
        echo "   /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
        exit 1
    fi
fi

# Check if keytool is available
if command -v keytool &> /dev/null; then
    echo "✅ keytool is available"
    echo ""
else
    echo "❌ keytool is not available"
    echo "Setting up Java environment..."
    export JAVA_HOME=$(/usr/libexec/java_home 2>/dev/null || echo "/opt/homebrew/opt/openjdk@11")
    export PATH="$JAVA_HOME/bin:$PATH"
fi

# Check for debug keystore
DEBUG_KEYSTORE="$HOME/.android/debug.keystore"

if [ ! -f "$DEBUG_KEYSTORE" ]; then
    echo "❌ Debug keystore not found at: $DEBUG_KEYSTORE"
    echo ""
    echo "Creating debug keystore by building the app..."
    flutter build apk --debug
    echo ""
fi

if [ -f "$DEBUG_KEYSTORE" ]; then
    echo "✅ Debug keystore found"
    echo ""
    echo "🔑 Generating SHA-1 fingerprint for DEBUG build:"
    echo "================================================"
    keytool -list -v -keystore "$DEBUG_KEYSTORE" -alias androiddebugkey -storepass android -keypass android | grep SHA1
    echo ""
    echo "📋 Copy the SHA-1 fingerprint above and add it to your Firebase project:"
    echo "   1. Go to Firebase Console: https://console.firebase.google.com/"
    echo "   2. Select your project: behealthy-78381"
    echo "   3. Go to Project Settings (gear icon)"
    echo "   4. Select your Android app"
    echo "   5. Click 'Add fingerprint'"
    echo "   6. Paste the SHA-1 fingerprint"
    echo "   7. Download the updated google-services.json"
    echo ""
else
    echo "❌ Could not find or create debug keystore"
    echo ""
    echo "🔧 Alternative methods to get SHA-1:"
    echo "===================================="
    echo ""
    echo "Method 1: Using Android Studio"
    echo "1. Install Android Studio"
    echo "2. Open the android folder of your project"
    echo "3. Open Gradle panel (right side)"
    echo "4. Navigate to: android > Tasks > android > signingReport"
    echo "5. Double-click signingReport"
    echo ""
    echo "Method 2: Using Gradle command"
    echo "cd android"
    echo "./gradlew signingReport"
    echo ""
    echo "Method 3: Manual keystore creation"
    echo "mkdir -p ~/.android"
    echo "keytool -genkey -v -keystore ~/.android/debug.keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname \"CN=Android Debug,O=Android,C=US\""
    echo ""
fi

echo "🚀 Next Steps:"
echo "=============="
echo "1. Add the SHA-1 fingerprint to Firebase Console"
echo "2. Download updated google-services.json"
echo "3. Replace android/app/google-services.json in your project"
echo "4. Test Google Sign-In on Android device/emulator"
echo ""
echo "📚 For more help, see: SHA1_FINGERPRINT_GUIDE.md"
