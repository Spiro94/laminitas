import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Splash screen shown during app initialization while auth state is loading.
/// GoRouter handles routing to /home or /login based on authProvider state.
/// This screen only shows during the async build() of AuthNotifier.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading Laminitas...'),
          ],
        ),
      ),
    );
  }
}
