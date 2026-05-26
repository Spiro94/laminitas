import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import '../../providers/album_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/album_service.dart';
import '../../router/app_router.dart';

class AlbumSelectionScreen extends ConsumerStatefulWidget {
  const AlbumSelectionScreen({super.key});

  @override
  ConsumerState<AlbumSelectionScreen> createState() => _AlbumSelectionScreenState();
}

class _AlbumSelectionScreenState extends ConsumerState<AlbumSelectionScreen> {
  final _log = Logger('AlbumSelectionScreen');
  final _inviteCodeController = TextEditingController();
  bool _isJoining = false;

  @override
  void dispose() {
    _inviteCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateAlbum() async {
    final user = ref.read(authProvider).value;
    if (user == null) {
      _log.warning('Attempted to create album while not logged in');
      return;
    }

    _log.info('User ${user.id} requested album creation');
    final service = ref.read(albumServiceProvider);
    try {
      await service.createAlbum(user.id);
      _log.info('Album created successfully for ${user.id}');
      ref.invalidate(albumProvider);
      ref.invalidate(albumStickersProvider);
      if (mounted) context.go(routeHome);
    } catch (e, stack) {
      _log.severe('Failed to create album', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create album: $e')),
        );
      }
    }
  }

  Future<void> _handleJoinAlbum() async {
    final code = _inviteCodeController.text.trim();
    if (code.isEmpty) return;

    final user = ref.read(authProvider).value;
    if (user == null) {
      _log.warning('Attempted to join album while not logged in');
      return;
    }

    _log.info('User ${user.id} attempting to join album with code: $code');
    final service = ref.read(albumServiceProvider);
    try {
      await service.joinAlbum(user.id, code);
      _log.info('Album joined successfully for ${user.id}');
      ref.invalidate(albumProvider);
      ref.invalidate(albumStickersProvider);
      if (mounted) context.go(routeHome);
    } catch (e, stack) {
      _log.severe('Failed to join album', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to join album: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Album')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.photo_album, size: 80),
            const SizedBox(height: 24),
            Text(
              _isJoining ? 'Join existing album' : 'Start your sticker collection',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _isJoining
                ? 'Enter the invite code shared by your friend.'
                : 'Create your own 2026 FIFA World Cup album or join a friend\'s.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 40),
            if (!_isJoining) ...[
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Create New Album'),
                onPressed: _handleCreateAlbum,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.group_add),
                label: const Text('Join Friend\'s Album'),
                onPressed: () => setState(() => _isJoining = true),
              ),
            ] else ...[
              TextField(
                controller: _inviteCodeController,
                decoration: const InputDecoration(
                  labelText: 'Invite Code',
                  hintText: 'e.g. AB1234',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _handleJoinAlbum,
                child: const Text('Join Album'),
              ),
              TextButton(
                onPressed: () => setState(() => _isJoining = false),
                child: const Text('Back'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
