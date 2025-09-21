import 'package:flutter/material.dart';
class AppColors {
  static const Color primary = Color(0xFF6C5CE7);
  static const Color secondary = Color(0xFFA29BFE);
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF2D3436);
  static const Color error = Color(0xFFE74C3C);
  static const Color success = Color(0xFF00B894);
  static const Color warning = Color(0xFFF39C12);
  // Text colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  // Additional missing colors
  static const Color accent = Color(0xFFA29BFE);
  static const Color lightGrey = Color(0xFFE0E0E0);
  static const Color info = Color(0xFF3498DB);
  static const Color sendColor = Color(0xFF27AE60);
  static const Color receiveColor = Color(0xFFE74C3C);
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  // Material Color
  static const MaterialColor grey = Colors.grey;
}
