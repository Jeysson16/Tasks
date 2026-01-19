import 'package:flutter/material.dart';

class AppTheme {
  static const primaryPurple = Color(0xFF7B61FF);
  static const primaryBlue = Color(0xFF4AC7FF);
  static const primaryOrange = Color(0xFFFFB74D);
  static const primaryPink = Color(0xFFFF74A4);
  static const background = Color(0xFFF9F9F9);
  static const darkText = Color(0xFF1F1F1F);
  static const lightText = Color(0xFF9E9E9E);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      primaryColor: primaryPurple,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        background: background,
        surface: Colors.white,
      ),
      fontFamily:
          'Poppins', // Idealmente usaríamos una fuente redondeada como en el diseño
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: darkText,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: darkText,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          color: darkText,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(
          color: lightText,
          fontSize: 14,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
            color: darkText, fontSize: 20, fontWeight: FontWeight.bold),
        iconTheme: IconThemeData(color: darkText),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPurple,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          shadowColor: primaryPurple.withOpacity(0.4),
        ),
      ),
    );
  }
}
