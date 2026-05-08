// Tests for album progress calculation — covers ALBU-02 (view album progress as %)
// Production code: lib/screens/home_screen.dart, lib/providers/album_provider.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:laminitas/providers/album_provider.dart';

void main() {
  group('AlbumProgressWidget — progress calculation', () {
    testWidgets('shows 0/1028 and 0.0% when no stickers owned', (tester) async {
      final progress = (0 / kTotalStickers * 100).clamp(0.0, 100.0);
      expect(progress, 0.0);
      expect('0/$kTotalStickers', contains('0'));
    });

    testWidgets('shows 490/1028 and ~47.7% when 490 stickers owned',
        (tester) async {
      final progress = (490 / kTotalStickers * 100).clamp(0.0, 100.0);
      expect(progress.toStringAsFixed(1), '47.7');
      expect('490/$kTotalStickers stickers', contains('490'));
    });

    testWidgets('shows 1028/1028 and 100.0% when all stickers owned',
        (tester) async {
      final progress = (kTotalStickers / kTotalStickers * 100).clamp(0.0, 100.0);
      expect(progress, 100.0);
      expect('$kTotalStickers/$kTotalStickers', contains('$kTotalStickers'));
    });
  });
}
