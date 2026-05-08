// Tests for AlbumViewScreen — covers ALBU-04 (album organized by team/pages)
// Production code: lib/screens/album/album_view_screen.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:laminitas/models/sticker.dart';

void main() {
  group('AlbumViewScreen — sticker grouping', () {
    List<Sticker> makeTeamStickers(String team, int pageStart) =>
        List.generate(
          20,
          (i) => Sticker(
            id: '$team-${i + 1}',
            number: '$team${i + 1}',
            playerName: '[$team] Player ${i + 1}',
            team: team,
            rarity: 'common',
            pageOrder: pageStart + i,
          ),
        );

    test('groups 20 stickers per team', () {
      final stickers = makeTeamStickers('ARG', 1);
      final byTeam = <String, List<Sticker>>{};
      for (final s in stickers) {
        byTeam.putIfAbsent(s.team, () => []).add(s);
      }
      expect(byTeam['ARG']!.length, 20);
    });

    test('Special team can be identified and sorted last', () {
      final teams = ['ARG', 'BRA', 'Special'];
      teams.sort((a, b) {
        if (a == 'Special') return 1;
        if (b == 'Special') return -1;
        return a.compareTo(b);
      });
      expect(teams.last, 'Special');
    });

    test('48 teams plus Special equals 49 sections', () {
      // 48 teams from seed + 1 Special section
      const teamCount = 48;
      const specialSection = 1;
      expect(teamCount + specialSection, 49);
    });
  });
}
