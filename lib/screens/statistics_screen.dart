import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/album_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumStickersAsync = ref.watch(albumStickersProvider);
    final stickersAsync = ref.watch(stickersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: stickersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (allStickers) => albumStickersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (albumStickers) {
            final ownedUnique = albumStickers.where((s) => s.totalOwnedCount > 0).length;
            final totalDuplicates = albumStickers.fold<int>(0, (sum, s) => sum + (s.totalOwnedCount > 1 ? s.totalOwnedCount - 1 : 0));

            // Group by team for team stats
            final Map<String, List<String>> stickersByTeam = {};
            for (var s in allStickers) {
              stickersByTeam.putIfAbsent(s.team, () => []).add(s.id);
            }

            final ownedStickerIds = albumStickers.where((s) => s.totalOwnedCount > 0).map((s) => s.stickerId).toSet();

            final teamStats = stickersByTeam.entries.map((entry) {
              final teamName = entry.key;
              final teamStickerIds = entry.value;
              final teamOwned = teamStickerIds.where((id) => ownedStickerIds.contains(id)).length;
              return _TeamStat(name: teamName, owned: teamOwned, total: teamStickerIds.length);
            }).toList()..sort((a, b) => b.percentage.compareTo(a.percentage));

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StatCard(
                  title: 'Overall Progress',
                  value: '$ownedUnique / ${allStickers.length}',
                  subtitle: '${(ownedUnique / allStickers.length * 100).toStringAsFixed(1)}%',
                ),
                const SizedBox(height: 16),
                _StatCard(
                  title: 'Total Duplicates',
                  value: totalDuplicates.toString(),
                  subtitle: 'Available for trading',
                ),
                const SizedBox(height: 24),
                Text('By Team', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ...teamStats.map((stat) => ListTile(
                  title: Text(stat.name),
                  trailing: Text('${stat.owned}/${stat.total}'),
                  subtitle: LinearProgressIndicator(value: stat.percentage),
                )),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;

  const _StatCard({required this.title, required this.value, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _TeamStat {
  final String name;
  final int owned;
  final int total;
  double get percentage => total > 0 ? owned / total : 0;

  _TeamStat({required this.name, required this.owned, required this.total});
}
