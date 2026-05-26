import 'dart:math';
import 'package:logging/logging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/album.dart';
import '../models/album_sticker.dart';
import '../models/sticker.dart';
import '../providers/supabase_provider.dart';

/// Service layer for album and sticker data operations.
/// Supports shared albums where multiple users can contribute to one pool.
class AlbumService {
  final SupabaseClient _client;
  final Logger _log = Logger('AlbumService');

  AlbumService(this._client);

  /// Fetch the first album associated with the user.
  /// For MVP, we assume a user primarily works with one album at a time.
  Future<Album?> fetchUserAlbum(String userId) async {
    _log.info('Fetching album for user: $userId');
    try {
      final userAlbumResponse = await _client
          .from('user_albums')
          .select('album_id')
          .eq('user_id', userId)
          .maybeSingle();

      if (userAlbumResponse == null) {
        _log.info('No album found for user: $userId');
        return null;
      }

      final albumId = userAlbumResponse['album_id'] as String;
      final albumResponse = await _client
          .from('albums')
          .select()
          .eq('id', albumId)
          .single();

      final album = Album.fromJson(albumResponse);
      _log.info('Successfully fetched album: ${album.id}');
      return album;
    } catch (e, stack) {
      _log.severe('Error fetching user album', e, stack);
      rethrow;
    }
  }

  /// Create a new album and associate the user as an owner.
  Future<Album> createAlbum(
    String userId, {
    String albumType = '2026_panini_world_cup',
    String name = '2026 FIFA World Cup',
  }) async {
    _log.info('Creating new album for user: $userId');
    try {
      final inviteCode = _generateInviteCode();

      // 1. Create the album
      final albumResponse = await _client
          .from('albums')
          .insert({
            'album_type': albumType,
            'name': name,
            'invite_code': inviteCode,
          })
          .select()
          .single();

      final album = Album.fromJson(albumResponse);
      _log.info('Album created in DB: ${album.id}');

      // 2. Associate user with the album
      await _client.from('user_albums').insert({
        'user_id': userId,
        'album_id': album.id,
      });
      _log.info('User $userId associated with album ${album.id}');

      return album;
    } catch (e, stack) {
      _log.severe('Error creating album', e, stack);
      rethrow;
    }
  }

  /// Join an existing album using an invite code.
  Future<Album> joinAlbum(String userId, String inviteCode) async {
    _log.info('User $userId joining album with code: $inviteCode');
    try {
      final albumResponse = await _client
          .from('albums')
          .select()
          .eq('invite_code', inviteCode.toUpperCase())
          .maybeSingle();

      if (albumResponse == null) {
        _log.warning('Invalid invite code attempt: $inviteCode');
        throw Exception('Invalid invite code');
      }

      final album = Album.fromJson(albumResponse);

      await _client.from('user_albums').insert({
        'user_id': userId,
        'album_id': album.id,
      });
      _log.info('User $userId successfully joined album ${album.id}');

      return album;
    } catch (e, stack) {
      _log.severe('Error joining album', e, stack);
      rethrow;
    }
  }

  /// Fetch all stickers from the catalog ordered by page_order.
  Future<List<Sticker>> fetchStickers() async {
    final response = await _client
        .from('stickers')
        .select()
        .order('page_order', ascending: true);

    return (response as List<dynamic>)
        .map((json) => Sticker.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch owned stickers for a specific album (shared pool).
  Future<List<AlbumSticker>> fetchAlbumStickers(String albumId) async {
    final response = await _client
        .from('album_stickers')
        .select()
        .eq('album_id', albumId);

    return (response as List<dynamic>)
        .map((json) => AlbumSticker.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Add a new physical copy of a sticker to an album.
  Future<void> addStickerCopy({
    required String userId,
    required String albumId,
    required String stickerId,
    String condition = 'unspecified',
  }) async {
    // 1. Ensure album_stickers record exists for this sticker in this album
    final albumStickerResponse = await _client
        .from('album_stickers')
        .select()
        .eq('album_id', albumId)
        .eq('sticker_id', stickerId)
        .maybeSingle();

    String albumStickerId;
    if (albumStickerResponse == null) {
      final insertResponse = await _client
          .from('album_stickers')
          .insert({
            'album_id': albumId,
            'sticker_id': stickerId,
          })
          .select()
          .single();
      albumStickerId = insertResponse['id'] as String;
    } else {
      albumStickerId = albumStickerResponse['id'] as String;
    }

    // 2. Insert the individual copy
    await _client.from('sticker_copies').insert({
      'album_sticker_id': albumStickerId,
      'owner_user_id': userId,
      'condition': condition,
    });
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    return String.fromCharCodes(Iterable.generate(
        6, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
  }
}

final albumServiceProvider = Provider<AlbumService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AlbumService(client);
});
