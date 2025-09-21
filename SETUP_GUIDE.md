# 🚀 InvoicePay Flutter App - Complete Setup Guide

## 📋 Prerequisites

Before running the app, make sure you have:

1. **Flutter SDK** (version 3.0.0 or higher)
2. **Dart SDK** (comes with Flutter)
3. **Android Studio** or **VS Code** with Flutter extensions
4. **Supabase Account** (free tier available)

## 🛠️ Setup Steps

### 1. Clone and Install Dependencies

```bash
# Navigate to your project directory
cd invoice_pay

# Install Flutter dependencies
flutter pub get

# Clean and get packages
flutter clean
flutter pub get
```

### 2. Supabase Setup

1. **Create Supabase Project:**
   - Go to [supabase.com](https://supabase.com)
   - Create a new project
   - Note down your project URL and anon key

2. **Setup Database:**
   - Go to SQL Editor in your Supabase dashboard
   - Copy and paste the entire content from `database_schema.sql`
   - Run the SQL script to create all tables, triggers, and policies

3. **Configure Environment:**
   - Update the `.env` file with your Supabase credentials:
   ```env
   SUPABASE_URL=your_supabase_project_url_here
   SUPABASE_ANON_KEY=your_supabase_anon_key_here
   ```

### 3. Run the App

```bash
# For Android
flutter run

# For iOS (macOS only)
flutter run -d ios

# For Web
flutter run -d web
```

## 📱 App Features

### ✅ Implemented Features

1. **Authentication System**
   - Email/Password login and signup
   - User profile management
   - Secure session handling

2. **Onboarding Flow**
   - Beautiful onboarding screens
   - App introduction and features

3. **Home Dashboard**
   - Wallet balance display
   - Quick action buttons
   - GST summary
   - Recent transactions

4. **Payment Features**
   - Send money to UPI IDs
   - Request money from others
   - QR code scanning (placeholder)
   - Transaction history

5. **Wallet Management**
   - Real-time balance updates
   - Transaction tracking
   - Balance locking for pending transactions

6. **GST Compliance**
   - Automatic invoice generation
   - GST calculation (18%)
   - Invoice PDF generation (ready for implementation)

7. **Real-time Updates**
   - Supabase realtime subscriptions
   - Live transaction updates
   - Notification system

### 🎨 UI/UX Features

- **Modern Material 3 Design**
- **Dark/Light theme support**
- **Responsive layout**
- **Smooth animations**
- **Custom components**
- **Gradient backgrounds**
- **Professional color scheme**

## 🗄️ Database Schema

The app uses PostgreSQL with the following main tables:

- **profiles** - User information and GST details
- **wallets** - User wallet balances
- **transactions** - All payment transactions
- **invoices** - GST-compliant invoices
- **notifications** - Real-time notifications

## 🔧 Configuration

### Environment Variables

Update `.env` file with:
```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
UPI_API_BASE_URL=https://api.upi-mock.com/v1
```

### App Configuration

- **App Name:** InvoicePay
- **Package:** com.example.invoice_pay
- **Version:** 1.0.0+1
- **Min SDK:** 21 (Android)
- **Target SDK:** 34 (Android)

## 📦 Dependencies

### Core Dependencies
- `flutter` - Core framework
- `supabase_flutter` - Backend integration
- `provider` - State management
- `go_router` - Navigation
- `google_fonts` - Typography

### UI Dependencies
- `flutter_svg` - SVG support
- `lottie` - Animations
- `cached_network_image` - Image caching

### Utility Dependencies
- `shared_preferences` - Local storage
- `flutter_secure_storage` - Secure storage
- `http` - API calls
- `intl` - Internationalization

### Feature Dependencies
- `qr_code_scanner` - QR scanning
- `pdf` - PDF generation
- `share_plus` - File sharing
- `url_launcher` - External links

## 🚀 Deployment

### Android
```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended)
flutter build appbundle --release
```

### iOS
```bash
# Build iOS app
flutter build ios --release
```

### Web
```bash
# Build web app
flutter build web --release
```

## 🔐 Security Features

- **Row Level Security (RLS)** enabled on all tables
- **JWT-based authentication** via Supabase
- **Secure API endpoints**
- **Input validation** on all forms
- **Encrypted local storage**

## 📊 Analytics & Monitoring

Ready for integration with:
- Firebase Analytics
- Crashlytics
- Performance Monitoring
- Custom event tracking

## 🎯 Next Steps

1. **Add Real UPI Integration**
   - Integrate with UPI payment gateways
   - Add bank account linking
   - Implement payment verification

2. **Enhanced Features**
   - Push notifications
   - Biometric authentication
   - Multi-language support
   - Advanced reporting

3. **Business Features**
   - Merchant onboarding
   - Bulk payments
   - Recurring payments
   - Advanced GST reporting

## 🐛 Troubleshooting

### Common Issues

1. **Supabase Connection Error**
   - Check your `.env` file
   - Verify Supabase project is active
   - Ensure RLS policies are set up

2. **Build Errors**
   - Run `flutter clean`
   - Delete `pubspec.lock`
   - Run `flutter pub get`

3. **Permission Issues**
   - Check camera permissions for QR scanning
   - Verify storage permissions

## 📞 Support

For issues or questions:
1. Check the Flutter documentation
2. Review Supabase documentation
3. Check the app logs for error details

## 🎉 You're Ready!

Your InvoicePay app is now ready to run! The app includes:

- ✅ Complete authentication system
- ✅ Modern UI with Material 3
- ✅ Real-time database integration
- ✅ Payment processing (mock)
- ✅ GST compliance features
- ✅ Responsive design
- ✅ Professional code structure

Happy coding! 🚀
