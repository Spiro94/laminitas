// Tests for AlbumSelectionScreen — covers ALBU-01 (create new album)
// Production code: lib/screens/album/album_selection_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laminitas/screens/album/album_selection_screen.dart';

void main() {
  group('AlbumSelectionScreen', () {
    testWidgets('displays 2026 Panini World Cup album option', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: AlbumSelectionScreen()),
        ),
      );
      expect(
        find.text('Start 2026 Panini World Cup Collection'),
        findsOneWidget,
      );
    });

    testWidgets('displays sticker count (1028) in description', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: AlbumSelectionScreen()),
        ),
      );
      // The text "1028" should appear in the description
      expect(find.textContaining('1028'), findsOneWidget);
    });
  });
}
