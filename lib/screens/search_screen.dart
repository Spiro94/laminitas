import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/album_provider.dart';
import '../../models/sticker.dart';
import 'album/sticker_details_sheet.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stickersAsync = ref.watch(stickersProvider);
    final albumStickersAsync = ref.watch(albumStickersProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search by number, player, or team...',
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _query = value.toLowerCase()),
        ),
      ),
      body: stickersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (stickers) {
          final filteredStickers = stickers.where((s) {
            return s.number.toLowerCase().contains(_query) ||
                s.playerName.toLowerCase().contains(_query) ||
                s.team.toLowerCase().contains(_query);
          }).toList();

          return albumStickersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (albumStickers) {
              final ownedMap = {for (final s in albumStickers) s.stickerId: s.totalOwnedCount};

              return ListView.builder(
                itemCount: filteredStickers.length,
                itemBuilder: (context, index) {
                  final sticker = filteredStickers[index];
                  final ownedCount = ownedMap[sticker.id] ?? 0;
                  return ListTile(
                    title: Text('${sticker.number} - ${sticker.playerName}'),
                    subtitle: Text(sticker.team),
                    trailing: CircleAvatar(
                      radius: 12,
                      backgroundColor: ownedCount > 0
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Colors.transparent,
                      child: Text(
                        ownedCount > 0 ? 'x$ownedCount' : '0',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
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
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
