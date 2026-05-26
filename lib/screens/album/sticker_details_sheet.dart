import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/sticker.dart';
import '../../models/album_sticker.dart';
import '../../providers/album_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/album_service.dart';

class StickerDetailsSheet extends ConsumerStatefulWidget {
  final Sticker sticker;
  final String albumId;

  const StickerDetailsSheet({
    super.key,
    required this.sticker,
    required this.albumId,
  });

  @override
  ConsumerState<StickerDetailsSheet> createState() => _StickerDetailsSheetState();
}

class _StickerDetailsSheetState extends ConsumerState<StickerDetailsSheet> {
  bool _isLoading = false;

  Future<void> _addCopy() async {
    final user = ref.read(authProvider).value;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      final service = ref.read(albumServiceProvider);
      await service.addStickerCopy(
        userId: user.id,
        albumId: widget.albumId,
        stickerId: widget.sticker.id,
      );
      ref.invalidate(albumStickersProvider);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding sticker: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final albumStickers = ref.watch(albumStickersProvider).value ?? [];
    final albumSticker = albumStickers.firstWhere(
      (s) => s.stickerId == widget.sticker.id,
      orElse: () => AlbumSticker(
        id: '',
        albumId: widget.albumId,
        stickerId: widget.sticker.id,
        totalOwnedCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.sticker.number} — ${widget.sticker.team}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      widget.sticker.playerName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              if (widget.sticker.rarity == 'special')
                const Icon(Icons.star, color: Colors.amber),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Owned in this album: ${albumSticker.totalOwnedCount}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _addCopy,
            icon: _isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.add),
            label: const Text('Add to Collection'),
          ),
          const SizedBox(height: 12),
          // In the future, we will list individual copies here with "Delete" or "Edit" buttons
        ],
      ),
    );
  }
}
