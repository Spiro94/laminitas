/// Records a user's ownership of one sticker in their album.
/// Maps to the `user_stickers` table in Supabase.
/// owned_count >= 1; values > 1 represent duplicates.
class UserSticker {
  final String id;
  final String userId;
  final String albumId;
  final String stickerId; // FK to stickers.id
  final int ownedCount; // 1 = owned once; >1 = duplicates
  final String? notes; // Optional condition notes

  const UserSticker({
    required this.id,
    required this.userId,
    required this.albumId,
    required this.stickerId,
    required this.ownedCount,
    this.notes,
  });

  factory UserSticker.fromJson(Map<String, dynamic> json) {
    return UserSticker(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      albumId: json['album_id'] as String,
      stickerId: json['sticker_id'] as String,
      ownedCount: json['owned_count'] as int? ?? 1,
      notes: json['notes'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is UserSticker && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
