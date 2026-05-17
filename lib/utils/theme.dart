import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

export '../core/theme/app_colors.dart';
export '../core/theme/app_text_styles.dart';
export '../core/theme/app_theme.dart';

class AppTheme {
  static const Color primaryColor = AppColors.primary;
  static const Color secondaryColor = AppColors.primaryLight;
  static const Color accentColor = AppColors.starYellow;
  static const Color backgroundColor = AppColors.scaffold;
  static const Color textPrimary = AppColors.textDark;
  static const Color textSecondary = AppColors.textMid;
  static const Color borderColor = AppColors.border;
  static const Color errorColor = AppColors.errorRed;
  static const Color successColor = AppColors.successGreen;

  static ThemeData get lightTheme => premiumLightTheme;
}

class AppConstants {
  static const String appName = 'ZARA';

  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;

  static const double iconSmall = 20.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;

  static const double fontSmall = 12.0;
  static const double fontMedium = 14.0;
  static const double fontLarge = 16.0;
  static const double fontXLarge = 18.0;
  static const double fontXXLarge = 24.0;
}
