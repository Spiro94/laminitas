import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/sticker.dart';
import '../../providers/album_provider.dart';

/// Displays the album organized by team pages (mirrors physical Panini album).
/// Each team is an expandable tile showing 20 sticker slots.
/// Special stickers shown as final section. (ALBU-04)
class AlbumViewScreen extends ConsumerWidget {
  const AlbumViewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stickersAsync = ref.watch(stickersProvider);
    final userStickersAsync = ref.watch(userStickersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Album')),
      body: stickersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading stickers: $e')),
        data: (stickers) => userStickersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error loading collection: $e')),
          data: (userStickers) {
            // Build a set of owned sticker IDs for O(1) lookup
            final ownedIds = userStickers.map((us) => us.stickerId).toSet();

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
                    .where((s) => ownedIds.contains(s.id))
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
                  children: teamStickers
                      .map(
                        (sticker) => _StickerSlotTile(
                          sticker: sticker,
                          isOwned: ownedIds.contains(sticker.id),
                        ),
                      )
                      .toList(),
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

class _StickerSlotTile extends StatelessWidget {
  final Sticker sticker;
  final bool isOwned;

  const _StickerSlotTile({required this.sticker, required this.isOwned});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: isOwned
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
            : Colors.grey.withValues(alpha: 0.2),
        child: Icon(
          isOwned ? Icons.check : Icons.remove,
          size: 16,
          color: isOwned
              ? Theme.of(context).colorScheme.primary
              : Colors.grey,
        ),
      ),
      title: Text(
        '${sticker.number} — ${sticker.playerName}',
        style: TextStyle(
          color: isOwned ? null : Colors.grey,
        ),
      ),
      subtitle: sticker.position != null ? Text(sticker.position!) : null,
      trailing: sticker.rarity == 'special'
          ? const Icon(Icons.star, color: Colors.amber, size: 16)
          : null,
    );
  }
}
