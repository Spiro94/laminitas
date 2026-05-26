/// Represents a user's album instance.
/// Maps to the `albums` table in Supabase.
class Album {
  final String id;
  final String albumType; // '2026_panini_world_cup'
  final String name; // '2026 FIFA World Cup'
  final String? description;
  final int totalStickers;
  final String? inviteCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Album({
    required this.id,
    required this.albumType,
    required this.name,
    this.description,
    required this.totalStickers,
    this.inviteCode,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id'] as String,
      albumType: json['album_type'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      totalStickers: json['total_stickers'] as int? ?? 1028,
      inviteCode: json['invite_code'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Album && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
