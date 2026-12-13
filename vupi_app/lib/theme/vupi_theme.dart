import 'package:flutter/material.dart';

class VupiTheme {
  static const navy = Color(0xFF15233B);
  static const cyan = Color(0xFF12CBE5);
  static const purple = Color(0xFF6928F5);
  static const canvas = Color(0xFFF6F8FC);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: purple,
      primary: purple,
      secondary: cyan,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE8ECF3)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF7F8FB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
