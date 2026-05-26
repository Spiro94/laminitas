import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/album.dart';
import '../models/album_sticker.dart';
import '../models/sticker.dart';
import '../providers/auth_provider.dart';
import '../services/album_service.dart';

/// Total stickers in Panini 2026 album (48 teams × 20 + 68 special).
const int kTotalStickers = 1028;

/// Fetches the current user's album. Returns null if no album exists yet.
final albumProvider = FutureProvider<Album?>((ref) async {
  // Riverpod 3.x: use .value (returns null when not in data state)
  final user = ref.watch(authProvider).value;
  if (user == null) return null;

  final service = ref.watch(albumServiceProvider);
  return service.fetchUserAlbum(user.id);
});

/// Fetches all 1028 stickers from the catalog (public reference data).
final stickersProvider = FutureProvider<List<Sticker>>((ref) async {
  final service = ref.watch(albumServiceProvider);
  return service.fetchStickers();
});

/// Fetches the shared pool of stickers for the current album.
final albumStickersProvider = FutureProvider<List<AlbumSticker>>((ref) async {
  final album = await ref.watch(albumProvider.future);
  if (album == null) return [];

  final service = ref.watch(albumServiceProvider);
  return service.fetchAlbumStickers(album.id);
});

/// Computes progress: (unique owned stickers / kTotalStickers) * 100, clamped 0-100.
final albumProgressProvider = Provider<double>((ref) {
  final albumStickers = ref.watch(albumStickersProvider).value ?? [];
  final ownedUnique = albumStickers.where((s) => s.totalOwnedCount > 0).length;
  return (ownedUnique / kTotalStickers * 100).clamp(0.0, 100.0);
});
