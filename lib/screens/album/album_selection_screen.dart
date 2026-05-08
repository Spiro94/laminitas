import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/album_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/album_service.dart';
import '../../router/app_router.dart';

/// Screen shown when user has no album yet.
/// Only option: start the 2026 Panini World Cup collection (ALBU-01).
class AlbumSelectionScreen extends ConsumerWidget {
  const AlbumSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Album')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.photo_album, size: 80),
            const SizedBox(height: 24),
            Text(
              'Start your sticker collection',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Track your progress collecting all 1028 stickers from the 2026 FIFA World Cup Panini album.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Start 2026 Panini World Cup Collection'),
              onPressed: () async {
                // Riverpod 3.x: .value returns null when not in data state
                final user = ref.read(authProvider).value;
                if (user == null) return;

                final service = ref.read(albumServiceProvider);
                try {
                  await service.createAlbum(user.id);
                  // Invalidate albumProvider so home screen re-fetches
                  ref.invalidate(albumProvider);
                  ref.invalidate(userStickersProvider);
                  if (context.mounted) context.go(routeHome);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to create album: $e')),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
