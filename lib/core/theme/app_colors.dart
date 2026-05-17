import 'package:flutter/material.dart';

class AppColors {
  static const Color scaffold = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF042F75);
  static const Color primaryLight = Color(0xFF0A4DB5);

  static const Color surfaceGrey = Color(0xFFF4F6FB);
  static const Color surfaceBlue = Color(0xFFEEF3FF);

  static const Color textDark = Color(0xFF0D1B3E);
  static const Color textMid = Color(0xFF3D567A);
  static const Color textMuted = Color(0xFF8A9BB5);

  static const Color border = Color(0xFFD6E0F0);
  static const Color borderFocus = Color(0xFF042F75);

  static const Color white = Color(0xFFFFFFFF);
  static const Color successGreen = Color(0xFF2E7D32);
  static const Color errorRed = Color(0xFFD32F2F);
  static const Color starYellow = Color(0xFFFFC107);

  // Dark UI section aliases (onboarding, auth panels, product cards)
  static const Color deepNavy = textDark;
  static const Color royalPurple = Color(0xFF0D1B3E);
  static const Color midPurple = Color(0xFF1E3A5F);
  static const Color goldAccent = primary;
  static const Color softLavender = textMuted;
  static const Color offWhite = Color(0xFFF8FAFC);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF042F75), Color(0xFF0A4DB5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0D1B3E), Color(0xFF042F75)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = primaryGradient;

  static const LinearGradient shimmerGradient = LinearGradient(
    colors: [Color(0xFFF4F6FB), Color(0xFFEEF3FF), Color(0xFFF4F6FB)],
    stops: [0.0, 0.5, 1.0],
  );
}
