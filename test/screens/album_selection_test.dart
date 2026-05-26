import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laminitas/screens/album/album_selection_screen.dart';

void main() {
  group('AlbumSelectionScreen', () {
    testWidgets('displays Create New Album option', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: AlbumSelectionScreen()),
        ),
      );
      expect(
        find.text('Create New Album'),
        findsOneWidget,
      );
    });

    testWidgets('displays Join Friend\'s Album option', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: AlbumSelectionScreen()),
        ),
      );
      expect(
        find.text('Join Friend\'s Album'),
        findsOneWidget,
      );
    });
  });
}
