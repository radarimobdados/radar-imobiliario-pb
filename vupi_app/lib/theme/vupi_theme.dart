import 'package:flutter/material.dart';

class VupiTheme {
  static const ink = Color(0xFF07101D);
  static const sidebar = Color(0xFF0D1726);
  static const topbar = Color(0xFF101D30);
  static const panel = Color(0xFF142238);
  static const panelRaised = Color(0xFF1B2D47);
  static const cyan = Color(0xFF23C7D8);
  static const purple = Color(0xFF8B72FF);
  static const muted = Color(0xFF91A2BA);
  static const border = Color(0xFF243750);
  static const canvas = Color(0xFF091321);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: cyan,
      primary: cyan,
      secondary: purple,
      surface: panel,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: topbar,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: panel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panelRaised,
        hintStyle: const TextStyle(color: muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
