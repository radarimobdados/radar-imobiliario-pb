import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/auth_screen.dart';
import 'screens/broker_screen.dart';
import 'screens/home_screen.dart';
import 'theme/vupi_theme.dart';

class VupiApp extends StatelessWidget {
  const VupiApp({super.key, required this.supabaseConfigured});

  final bool supabaseConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VUPI',
      debugShowCheckedModeBanner: false,
      theme: VupiTheme.light,
      home: supabaseConfigured
          ? const HomeScreen()
          : const _ConfigurationScreen(),
      routes: {
        AuthScreen.routeName: (_) => const AuthScreen(),
        BrokerScreen.routeName: (_) => const BrokerScreen(),
      },
    );
  }
}

class _ConfigurationScreen extends StatelessWidget {
  const _ConfigurationScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _VupiWordmark(),
                const SizedBox(height: 24),
                const Text(
                  'Falta configurar a conexão segura.',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Execute o aplicativo informando SUPABASE_URL e '
                  'SUPABASE_PUBLISHABLE_KEY por dart-define. '
                  'Não utilize service_role no aplicativo.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VupiWordmark extends StatelessWidget {
  const _VupiWordmark();

  @override
  Widget build(BuildContext context) => const Text(
        'VUPI.',
        style: TextStyle(
          color: Color(0xFF15233B),
          fontSize: 44,
          fontWeight: FontWeight.w900,
          letterSpacing: -2,
        ),
      );
}
