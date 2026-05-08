import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/album.dart';
import '../models/sticker.dart';
import '../models/user_sticker.dart';
import '../providers/supabase_provider.dart';

/// Service layer for album and sticker data operations.
/// Phase 1: Online-only. All operations go directly to Supabase.
/// DATA-03: No local persistence; connection required for all reads/writes.
class AlbumService {
  final SupabaseClient _client;
  const AlbumService(this._client);

  /// Fetch the user's album for the given album type.
  /// Returns null if no album exists yet.
  Future<Album?> fetchAlbum(
    String userId, {
    String albumType = '2026_panini_world_cup',
  }) async {
    final response = await _client
        .from('albums')
        .select()
        .eq('user_id', userId)
        .eq('album_type', albumType)
        .maybeSingle();

    if (response == null) return null;
    return Album.fromJson(response);
  }

  /// Create a new album for the user.
  /// Supabase enforces UNIQUE(user_id, album_type) — no duplicates.
  Future<Album> createAlbum(
    String userId, {
    String albumType = '2026_panini_world_cup',
  }) async {
    final response = await _client
        .from('albums')
        .insert({
          'user_id': userId,
          'album_type': albumType,
          'name': '2026 FIFA World Cup',
        })
        .select()
        .single();

    return Album.fromJson(response);
  }

  /// Fetch all stickers from the catalog ordered by page_order.
  /// Returns all 1028 Panini 2026 stickers (public reference data).
  Future<List<Sticker>> fetchStickers() async {
    final response = await _client
        .from('stickers')
        .select()
        .order('page_order', ascending: true);

    return (response as List<dynamic>)
        .map((json) => Sticker.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch user's owned stickers for a specific album.
  /// RLS ensures only authenticated user's own records are returned.
  Future<List<UserSticker>> fetchUserStickers(
    String userId,
    String albumId,
  ) async {
    final response = await _client
        .from('user_stickers')
        .select()
        .eq('user_id', userId)
        .eq('album_id', albumId);

    return (response as List<dynamic>)
        .map((json) => UserSticker.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}

final albumServiceProvider = Provider<AlbumService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AlbumService(client);
});
