import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants/supabase_config.dart';
import 'constants/theme.dart';
import 'providers/auth_provider.dart';
import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Setup logging
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    if (kDebugMode) {
      print('${record.level.name}: ${record.time}: ${record.loggerName}: ${record.message}');
      if (record.error != null) {
        print('Error: ${record.error}');
      }
      if (record.stackTrace != null) {
        print('StackTrace: ${record.stackTrace}');
      }
    }
  });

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

class LaminitasApp extends ConsumerWidget {
  const LaminitasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch authProvider to ensure it's being tracked and triggers router redirects
    ref.watch(authProvider);
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Laminitas',
      theme: appTheme,
      routerConfig: router,
    );
  }
}
