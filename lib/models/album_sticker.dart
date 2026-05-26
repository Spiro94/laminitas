/// Represents a sticker's status within a shared album.
/// Maps to the `album_stickers` table in Supabase.
class AlbumSticker {
  final String id;
  final String albumId;
  final String stickerId;
  final int totalOwnedCount;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AlbumSticker({
    required this.id,
    required this.albumId,
    required this.stickerId,
    required this.totalOwnedCount,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AlbumSticker.fromJson(Map<String, dynamic> json) {
    return AlbumSticker(
      id: json['id'] as String,
      albumId: json['album_id'] as String,
      stickerId: json['sticker_id'] as String,
      totalOwnedCount: json['total_owned_count'] as int? ?? 0,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AlbumSticker && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
