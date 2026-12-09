import 'package:flutter/material.dart';

/// Editorial botanical color palette and typography tokens for Mirza App.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF3F1E8);
  static const Color surface = Color(0xFFFAF9F4);
  static const Color border = Color(0xFFE1DFD4);

  static const Color primaryGreen = Color(0xFF3E5625);
  static const Color primaryGreenLight = Color(0xFF536B39);
  static const Color accentGreen = Color(0xFF5A7D36);

  static const Color textPrimary = Color(0xFF1D1E19);
  static const Color textSecondary = Color(0xFF6B6C61);
  static const Color textOnDarkMuted = Color(0xFFC9D4BA);

  static const Color healthyBg = Color(0xFFE4EDDD);
  static const Color healthyText = Color(0xFF4D732E);

  static const Color warningBg = Color(0xFFF4ECD4);
  static const Color warningText = Color(0xFF946E1E);

  static const Color alertBg = Color(0xFFF4DFDA);
  static const Color alertText = Color(0xFFA3483B);
}

class AppTypography {
  AppTypography._();

  static const String serifFamily = 'Georgia';

  static const TextStyle eyebrow = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.4,
    color: AppColors.textSecondary,
  );

  static const TextStyle pageTitle = TextStyle(
    fontFamily: serifFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.15,
  );

  static const TextStyle bannerTitle = TextStyle(
    fontFamily: serifFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
  );

  static const TextStyle statValue = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.1,
  );

  static const TextStyle statLabel = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.1,
    color: AppColors.textSecondary,
  );

  static const TextStyle plantName = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  static const TextStyle diagnosisItalic = TextStyle(
    fontFamily: serifFamily,
    fontSize: 13.5,
    fontStyle: FontStyle.italic,
    color: AppColors.textSecondary,
    height: 1.3,
  );

  static const TextStyle timestamp = TextStyle(
    fontSize: 11.5,
    color: AppColors.textSecondary,
    height: 1.3,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryGreen,
      surface: AppColors.surface,
    ),
    dividerColor: AppColors.border,
  );
}
