import 'package:flutter/material.dart';

class AppColors {
  // Light Theme Colors
  static const Color lightPrimaryStart = Color(0xFF1565C0); // Deep Blue
  static const Color lightPrimaryEnd = Color(0xFF00ACC1); // Cyan
  static const Color lightSecondaryStart = Color(0xFFFFA726); // Amber
  static const Color lightSecondaryEnd = Color(0xFFFF7043); // Orange
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightError = Color(0xFFD32F2F);
  static const Color lightSuccess = Color(0xFF388E3C);
  static const Color lightWarning = Color(0xFFF57C00);

  // Dark Theme Colors
  static const Color darkPrimaryStart = Color(0xFF42A5F5); // Light Blue
  static const Color darkPrimaryEnd = Color(0xFF26C6DA); // Cyan
  static const Color darkSecondaryStart = Color(0xFFFFB74D); // Light Amber
  static const Color darkSecondaryEnd = Color(0xFFFF8A65); // Light Orange
  static const Color darkSurface = Color(0xFF2C2C2C);
  static const Color darkBackground = Color(0xFF121212); // Very dark grey
  static const Color darkError = Color(0xFFEF5350);
  static const Color darkSuccess = Color(0xFF66BB6A);
  static const Color darkWarning = Color(0xFFFFA726);

  // Gradients
  static const LinearGradient lightPrimaryGradient = LinearGradient(
    colors: [lightPrimaryStart, lightPrimaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lightSecondaryGradient = LinearGradient(
    colors: [lightSecondaryStart, lightSecondaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkPrimaryGradient = LinearGradient(
    colors: [darkPrimaryStart, darkPrimaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkSecondaryGradient = LinearGradient(
    colors: [darkSecondaryStart, darkSecondaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
