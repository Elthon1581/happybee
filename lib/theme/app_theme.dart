import 'package:flutter/material.dart';

class AppTheme {
  static const Color honeyPrimary = Color(0xFFFFC107);
  static const Color skySecondary = Color(0xFF0288D1);
  static const Color mintAccent = Color(0xFF00BFA5);
  static const Color creamBackground = Color(0xFFFFFDF7);
  static const Color charcoalText = Color(0xFF1E293B);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: creamBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: honeyPrimary,
        primary: honeyPrimary,
        onPrimary: charcoalText,
        secondary: skySecondary,
        onSecondary: Colors.white,
        tertiary: mintAccent,
        surface: Colors.white,
        onSurface: charcoalText,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: skySecondary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: honeyPrimary,
          foregroundColor: charcoalText,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}