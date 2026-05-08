/// Represents one sticker in the Panini 2026 album catalog.
/// Maps to the `stickers` table in Supabase (read-only reference data).
class Sticker {
  final String id;
  final String number; // e.g. 'ARG1', 'S001'
  final String playerName; // e.g. '[ARG] Player 1'
  final String team; // e.g. 'ARG', 'Special'
  final String? position; // 'Forward', 'Midfielder', etc.
  final String rarity; // 'common', 'special'
  final int pageOrder; // Sort order in album

  const Sticker({
    required this.id,
    required this.number,
    required this.playerName,
    required this.team,
    this.position,
    required this.rarity,
    required this.pageOrder,
  });

  factory Sticker.fromJson(Map<String, dynamic> json) {
    return Sticker(
      id: json['id'] as String,
      number: json['number'] as String,
      playerName: json['player_name'] as String,
      team: json['team'] as String,
      position: json['position'] as String?,
      rarity: json['rarity'] as String? ?? 'common',
      pageOrder: json['page_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'player_name': playerName,
        'team': team,
        'position': position,
        'rarity': rarity,
        'page_order': pageOrder,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Sticker && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
