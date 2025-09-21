import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/onboarding_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/home_screen.dart';
import '../screens/send_money_screen.dart';
import '../screens/request_money_screen.dart';
import '../screens/scan_qr_screen.dart';
import '../screens/transactions_screen.dart';
import '../screens/transaction_detail_screen.dart';
import '../screens/invoices_screen.dart';
import '../screens/invoice_detail_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/profile_setup_screen.dart';
import '../screens/gst_verify_screen.dart';
import '../screens/splash_screen.dart';

class AppRouter {
  static final GoRouter _router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isLoggedIn = authProvider.isAuthenticated;
      final isOnboardingCompleted = authProvider.isOnboardingCompleted;

      // If not logged in and not on auth screens, redirect to login
      if (!isLoggedIn && !_isAuthRoute(state.matchedLocation)) {
        return '/login';
      }

      // If logged in but onboarding not completed, redirect to onboarding
      if (isLoggedIn && !isOnboardingCompleted && !_isOnboardingRoute(state.matchedLocation)) {
        return '/onboarding';
      }

      // If logged in and onboarding completed, redirect to home
      if (isLoggedIn && isOnboardingCompleted && state.matchedLocation == '/login') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/send-money',
        name: 'send-money',
        builder: (context, state) => const SendMoneyScreen(),
      ),
      GoRoute(
        path: '/request-money',
        name: 'request-money',
        builder: (context, state) => const RequestMoneyScreen(),
      ),
      GoRoute(
        path: '/scan-qr',
        name: 'scan-qr',
        builder: (context, state) => const ScanQRScreen(),
      ),
      GoRoute(
        path: '/transactions',
        name: 'transactions',
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: '/transaction-detail/:id',
        name: 'transaction-detail',
        builder: (context, state) {
          final transactionId = state.pathParameters['id']!;
          return TransactionDetailScreen(transactionId: transactionId);
        },
      ),
      GoRoute(
        path: '/invoices',
        name: 'invoices',
        builder: (context, state) => const InvoicesScreen(),
      ),
      GoRoute(
        path: '/invoice-detail/:id',
        name: 'invoice-detail',
        builder: (context, state) {
          final invoiceId = state.pathParameters['id']!;
          return InvoiceDetailScreen(invoiceId: invoiceId);
        },
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        name: 'profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/gst-verify',
        name: 'gst-verify',
        builder: (context, state) => const GSTVerifyScreen(),
      ),
    ],
  );

  static GoRouter get router => _router;

  static bool _isAuthRoute(String location) {
    return location == '/login' || location == '/signup' || location == '/splash';
  }

  static bool _isOnboardingRoute(String location) {
    return location == '/onboarding' || location == '/profile-setup' || location == '/gst-verify';
  }
}
