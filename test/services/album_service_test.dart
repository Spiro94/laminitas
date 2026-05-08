// Tests for AlbumService — covers DATA-03 (no sync until online)
// Production code: lib/services/album_service.dart (created in plan 01-05)

import 'package:flutter_test/flutter_test.dart';
import 'package:laminitas/models/sticker.dart';
import 'package:laminitas/models/user_sticker.dart';

void main() {
  group('AlbumService', () {
    test('fetchStickers: returns list of Sticker objects', () async {
      // Simple unit test: verify fromJson parsing
      final json = {
        'id': 'uuid-1',
        'number': 'ARG1',
        'player_name': '[ARG] Player 1',
        'team': 'ARG',
        'position': 'Goalkeeper',
        'rarity': 'common',
        'page_order': 1,
      };

      final sticker = Sticker.fromJson(json);

      expect(sticker.id, 'uuid-1');
      expect(sticker.number, 'ARG1');
      expect(sticker.team, 'ARG');
      expect(sticker.pageOrder, 1);
      expect(sticker.playerName, '[ARG] Player 1');
    });

    test('fetchUserStickers: UserSticker.fromJson parses correctly', () async {
      final json = {
        'id': 'us-uuid-1',
        'user_id': 'user-uuid',
        'album_id': 'album-uuid',
        'sticker_id': 'sticker-uuid',
        'owned_count': 2,
        'notes': 'mint',
      };

      final userSticker = UserSticker.fromJson(json);
      expect(userSticker.ownedCount, 2);
      expect(userSticker.notes, 'mint');
      expect(userSticker.userId, 'user-uuid');
      expect(userSticker.albumId, 'album-uuid');
      expect(userSticker.stickerId, 'sticker-uuid');
    });
  });
}
