/// Represents a user's album instance.
/// Maps to the `albums` table in Supabase.
class Album {
  final String id;
  final String userId;
  final String albumType; // '2026_panini_world_cup'
  final String name; // '2026 FIFA World Cup'
  final DateTime createdAt;
  final DateTime updatedAt;

  const Album({
    required this.id,
    required this.userId,
    required this.albumType,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      albumType: json['album_type'] as String,
      name: json['name'] as String,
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
