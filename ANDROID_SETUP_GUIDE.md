# 📱 Android Setup Guide - InvoicePay App

## ✅ **Complete Requirements to Run on Android**

### 🔧 **Prerequisites (Install These First):**

1. **Flutter SDK** (3.0.0 or higher)
   ```bash
   # Download from: https://flutter.dev/docs/get-started/install
   # Add to PATH: export PATH="$PATH:`pwd`/flutter/bin"
   ```

2. **Android Studio** (Latest version)
   ```bash
   # Download from: https://developer.android.com/studio
   # Install Android SDK, Android SDK Platform-Tools, Android SDK Build-Tools
   ```

3. **Java Development Kit (JDK) 11**
   ```bash
   # Download from: https://adoptium.net/
   # Set JAVA_HOME environment variable
   ```

4. **Android Device or Emulator**
   - Physical Android device with USB debugging enabled
   - OR Android Virtual Device (AVD) in Android Studio

### 📋 **All Required Files (Already Created):**

✅ **Core Flutter Files:**
- `pubspec.yaml` - All dependencies configured
- `lib/main.dart` - App entry point
- `.env` - Environment variables (UPDATE WITH YOUR SUPABASE CREDENTIALS)

✅ **Android Configuration:**
- `android/app/build.gradle.kts` - Android build configuration
- `android/build.gradle.kts` - Project build configuration
- `android/app/src/main/AndroidManifest.xml` - Permissions and app config
- `android/app/src/main/kotlin/com/example/invoice_pay/MainActivity.kt` - Main activity

✅ **All Dependencies (38 packages):**
- `supabase_flutter` - Backend integration
- `provider` - State management
- `go_router` - Navigation
- `google_fonts` - Typography
- `flutter_svg` - SVG support
- `lottie` - Animations
- `qr_code_scanner` - QR scanning
- `pdf` - PDF generation
- `share_plus` - File sharing
- `permission_handler` - Permissions
- `http` - API calls
- And 28 more packages...

✅ **All Screens (12 screens):**
- Splash, Onboarding, Login, Signup
- Home, Send Money, Request Money, Scan QR
- Transactions, Invoices, Notifications, Profile

✅ **All Services:**
- SupabaseService, UPIService, InvoiceService, NotificationService

✅ **Database Schema:**
- `database_schema_fixed.sql` - Complete PostgreSQL schema

### 🚀 **Step-by-Step Setup:**

#### **Step 1: Verify Flutter Installation**
```bash
flutter doctor
```
**Expected Output:**
```
Doctor summary (to see all details, run flutter doctor -v):
[✓] Flutter (Channel stable, 3.x.x, on macOS, locale en-US)
[✓] Android toolchain - develop for Android devices
[✓] VS Code (version 1.x.x)
[✓] Connected device (1 available)
[✓] Network resources
```

#### **Step 2: Setup Supabase (REQUIRED)**
1. Go to [supabase.com](https://supabase.com)
2. Create account and new project
3. Get your credentials:
   - Project URL: `https://your-project-id.supabase.co`
   - Anon Key: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`
4. Update `.env` file:
   ```env
   SUPABASE_URL=https://your-project-id.supabase.co
   SUPABASE_ANON_KEY=your_actual_anon_key_here
   ```
5. Run database schema in Supabase SQL Editor

#### **Step 3: Install Dependencies**
```bash
cd invoice_pay
flutter pub get
```

#### **Step 4: Enable Developer Options on Android Device**
1. Go to **Settings** → **About Phone**
2. Tap **Build Number** 7 times
3. Go back to **Settings** → **Developer Options**
4. Enable **USB Debugging**
5. Connect device via USB

#### **Step 5: Run the App**
```bash
# Check connected devices
flutter devices

# Run on Android device
flutter run

# Or run on specific device
flutter run -d <device-id>
```

### 📱 **Android Permissions Configured:**

✅ **Internet Access** - For Supabase API calls
✅ **Camera** - For QR code scanning
✅ **Storage** - For PDF generation and file sharing
✅ **Network State** - For connectivity checks

### 🔧 **Troubleshooting Common Issues:**

#### **Issue 1: "No devices found"**
```bash
# Enable USB debugging on device
# Check USB connection
adb devices
```

#### **Issue 2: "Gradle build failed"**
```bash
flutter clean
flutter pub get
cd android && ./gradlew clean && cd ..
flutter run
```

#### **Issue 3: "Supabase connection failed"**
- Check `.env` file has correct credentials
- Verify Supabase project is active
- Check internet connection

#### **Issue 4: "Permission denied"**
- Grant camera permission when prompted
- Check device settings for app permissions

### 📊 **App Features Ready:**

✅ **Authentication** - Login/Signup with Supabase
✅ **Wallet** - Real-time balance tracking
✅ **Payments** - Send/Request money
✅ **QR Scanning** - Camera-based QR code scanning
✅ **Transactions** - Complete transaction history
✅ **Invoices** - GST-compliant PDF generation
✅ **Notifications** - Real-time notifications
✅ **Offline Support** - Local data caching

### 🎯 **Quick Test Commands:**

```bash
# Check Flutter setup
flutter doctor

# Check connected devices
flutter devices

# Install dependencies
flutter pub get

# Run app
flutter run

# Build APK
flutter build apk --debug
```

### 📱 **Expected App Flow:**

1. **Splash Screen** → App logo animation
2. **Onboarding** → 3 slides introducing features
3. **Login/Signup** → Email/password authentication
4. **Home Dashboard** → Wallet, quick actions, GST summary
5. **Send Money** → UPI payment interface
6. **Scan QR** → Camera-based QR scanning
7. **Transactions** → Payment history
8. **Invoices** → GST-compliant invoices
9. **Notifications** → Real-time alerts

### 🚀 **Your App is Ready!**

**Everything is configured and ready to run on Android!**

Just follow the steps above and your InvoicePay app will run perfectly on any Android device in developer mode.

**Need help?** Check the console output for any error messages and refer to the troubleshooting section above.
