/// Represents an individual physical sticker copy owned by a user.
/// Maps to the `sticker_copies` table in Supabase.
class StickerCopy {
  final String id;
  final String albumStickerId;
  final String ownerUserId;
  final String condition; // 'mint', 'near-mint', 'good', 'fair', 'poor', 'unspecified'
  final String? notes;
  final DateTime? acquiredDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StickerCopy({
    required this.id,
    required this.albumStickerId,
    required this.ownerUserId,
    required this.condition,
    this.notes,
    this.acquiredDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StickerCopy.fromJson(Map<String, dynamic> json) {
    return StickerCopy(
      id: json['id'] as String,
      albumStickerId: json['album_sticker_id'] as String,
      ownerUserId: json['owner_user_id'] as String,
      condition: json['condition'] as String? ?? 'unspecified',
      notes: json['notes'] as String?,
      acquiredDate: json['acquired_date'] != null
          ? DateTime.parse(json['acquired_date'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is StickerCopy && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
