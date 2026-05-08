import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants/supabase_config.dart';
import 'constants/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(
    const ProviderScope(
      child: LaminitasApp(),
    ),
  );
}

class LaminitasApp extends StatelessWidget {
  const LaminitasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laminitas',
      theme: appTheme,
      home: const Scaffold(
        body: Center(
          child: Text('Laminitas — Phase 1 in progress'),
        ),
      ),
    );
  }
}
