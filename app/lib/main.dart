
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const url = String.fromEnvironment('SUPABASE_URL');
  const publishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  if (url.isNotEmpty && publishableKey.isNotEmpty) {
    await Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
    );
  }

  runApp(
    const ProviderScope(
      child: RadarApp(),
    ),
  );
}
