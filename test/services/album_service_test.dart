// Tests for AlbumService — covers DATA-03 (no sync until online)
// Production code: lib/services/album_service.dart (created in plan 01-05)

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlbumService', () {
    test(
      'fetchAlbumStickers: returns sticker list from Supabase',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-05',
    );

    test(
      'fetchUserStickers: returns only stickers for authenticated user_id',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-05',
    );
  });
}
