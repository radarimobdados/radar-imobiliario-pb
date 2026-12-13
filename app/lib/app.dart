import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/auth_screen.dart';
import 'features/catalog/public_catalog_screen.dart';
import 'features/shell/app_shell.dart';

class RadarApp extends StatelessWidget {
  const RadarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const PublicCatalogScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, __) => const AuthScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (_, __) => const AppShell(),
        ),
      ],
    );

    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFF080F1D),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF54B5FF),
        secondary: Color(0xFF27C7D8),
        surface: Color(0xFF121E31),
        error: Color(0xFFFF6B75),
      ),
    );

    return MaterialApp.router(
      title: 'Radar Imobiliário PB',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.interTextTheme(base.textTheme),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF121E31),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      routerConfig: router,
    );
  }
}
