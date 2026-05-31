import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color backgroundPrimary = Color(0xFF0B1220);
  static const Color backgroundSecondary = Color(0xFF141F36);
  static const Color backgroundTertiary = Color(0xFF1E2C48);
  static const Color surface = Color(0xFF152039);
  static const Color surfaceElevated = Color(0xFF1F2D4A);
  static const Color surfaceContrast = Color(0xFF233552);
  static const Color border = Color(0xFF2E3E5C);

  static const Color coralRed = Color(0xFFFB7185);
  static const Color electricBlue = Color(0xFF38BDF8);
  static const Color mintTeal = Color(0xFF5EEAD4);
  static const Color gold = Color(0xFFFACC15);
  static const Color successGreen = Color(0xFF22C55E);
  static const Color warningAmber = Color(0xFFF97316);
  static const Color errorRed = Color(0xFFF43F5E);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFFCBD5E1);
  static const Color textInverse = Color(0xFF0F172A);

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  static const Gradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricBlue, coralRed],
  );
  static const Gradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mintTeal, Color(0xFF10B981)],
  );
}
