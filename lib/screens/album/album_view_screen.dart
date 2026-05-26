import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/sticker.dart';
import '../../providers/album_provider.dart';
import 'sticker_details_sheet.dart';

/// Displays the album organized by team pages (mirrors physical Panini album).
/// Each team is an expandable tile showing 20 sticker slots.
/// Special stickers shown as final section. (ALBU-04)
class AlbumViewScreen extends ConsumerWidget {
  const AlbumViewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stickersAsync = ref.watch(stickersProvider);
    final albumStickersAsync = ref.watch(albumStickersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Album')),
      body: stickersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading stickers: $e')),
        data: (stickers) => albumStickersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error loading collection: $e')),
          data: (albumStickers) {
            // Map sticker IDs to their album sticker info
            final ownedMap = {
              for (final s in albumStickers) s.stickerId: s
            };

            // Group stickers by team, maintaining page_order
            final Map<String, List<Sticker>> byTeam = {};
            for (final sticker in stickers) {
              byTeam.putIfAbsent(sticker.team, () => []).add(sticker);
            }

            // Teams sorted by first sticker's page_order (mirrors album order)
            // Special team always last
            final teams = byTeam.keys.toList()
              ..sort((a, b) {
                if (a == 'Special') return 1;
                if (b == 'Special') return -1;
                final aOrder = byTeam[a]!.first.pageOrder;
                final bOrder = byTeam[b]!.first.pageOrder;
                return aOrder.compareTo(bOrder);
              });

            return ListView.builder(
              itemCount: teams.length,
              itemBuilder: (context, index) {
                final team = teams[index];
                final teamStickers = byTeam[team]!;
                final ownedCount = teamStickers
                    .where((s) => ownedMap.containsKey(s.id) && ownedMap[s.id]!.totalOwnedCount > 0)
                    .length;

                return ExpansionTile(
                  key: ValueKey(team),
                  title: Text(team),
                  subtitle: Text('$ownedCount / ${teamStickers.length}'),
                  trailing: _buildTeamProgressChip(
                    context,
                    ownedCount,
                    teamStickers.length,
                  ),
                  children: teamStickers.map((sticker) {
                    final albumSticker = ownedMap[sticker.id];
                    return _StickerSlotTile(
                      sticker: sticker,
                      ownedCount: albumSticker?.totalOwnedCount ?? 0,
                    );
                  }).toList(),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildTeamProgressChip(
    BuildContext context,
    int owned,
    int total,
  ) {
    final pct = total > 0 ? (owned / total * 100).round() : 0;
    final color = owned == total
        ? Colors.green
        : owned > 0
            ? Colors.orange
            : Colors.grey;
    return Chip(
      label: Text('$pct%'),
      backgroundColor: color.withValues(alpha: 0.2),
      labelStyle: TextStyle(color: color),
    );
  }
}

class _StickerSlotTile extends ConsumerWidget {
  final Sticker sticker;
  final int ownedCount;

  const _StickerSlotTile({required this.sticker, required this.ownedCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOwned = ownedCount > 0;
    return ListTile(
      dense: true,
      onTap: () async {
        final album = await ref.read(albumProvider.future);
        if (album == null || !context.mounted) return;

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) => StickerDetailsSheet(
            sticker: sticker,
            albumId: album.id,
          ),
        );
      },
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: isOwned
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
            : Colors.grey.withValues(alpha: 0.2),
        child: Text(
          ownedCount > 1 ? 'x$ownedCount' : (isOwned ? '✓' : ''),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isOwned
                ? Theme.of(context).colorScheme.primary
                : Colors.grey,
          ),
        ),
      ),
      title: Text(
        '${sticker.number} — ${sticker.playerName}',
        style: TextStyle(
          color: isOwned ? null : Colors.grey,
        ),
      ),
      subtitle: sticker.position != null ? Text(sticker.position!) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sticker.rarity == 'special')
            const Icon(Icons.star, color: Colors.amber, size: 16),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}
