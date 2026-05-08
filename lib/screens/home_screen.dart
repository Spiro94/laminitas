import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/album_provider.dart';
import '../providers/auth_provider.dart';
import '../router/app_router.dart';

/// Home screen: shows album progress summary and navigates to album view.
/// Shown after successful authentication.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumAsync = ref.watch(albumProvider);
    final userStickersAsync = ref.watch(userStickersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laminitas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => ref.read(authProvider.notifier).signOut(),
          ),
        ],
      ),
      body: albumAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (album) {
          // No album yet — show start collection button
          if (album == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.photo_album, size: 80),
                  const SizedBox(height: 16),
                  const Text('You have no album yet.'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Start My Collection'),
                    onPressed: () => context.push(routeAlbumSelection),
                  ),
                ],
              ),
            );
          }

          // Album exists — show progress and navigation
          return userStickersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text('Error loading stickers: $e')),
            data: (userStickers) {
              final owned = userStickers.length;
              final pct =
                  (owned / kTotalStickers * 100).clamp(0.0, 100.0);

              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text(
                              album.name,
                              style:
                                  Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 16),
                            // Progress display (ALBU-02)
                            Text(
                              '$owned/$kTotalStickers stickers (${pct.toStringAsFixed(1)}%)',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall,
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: pct / 100,
                              minHeight: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.grid_view),
                      label: const Text('View Album by Team'),
                      onPressed: () => context.push(routeAlbum),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
