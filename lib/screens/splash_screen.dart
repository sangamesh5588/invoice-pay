import 'package:flutter/material.dart';
import 'package:invoice_pay/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

@override
void initState() {
  super.initState();
  print("⏳ SplashScreen started - waiting 2 seconds...");

  Future.delayed(const Duration(seconds: 2), () {
    if (!mounted) {
      print("🚫 SplashScreen was disposed before navigation");
      return;
    }

    print("🚀 Navigating to Login Screen...");
    Navigator.pushReplacementNamed(context, AppRoutes.login)
        .catchError((e) {
      print("❌ Navigation to login FAILED: $e");
    });
  });
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4A90E2), Color(0xFF50E3C2)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/app_logo.png',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 30),
              const Text(
                "Welcome to InvoicePay",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}