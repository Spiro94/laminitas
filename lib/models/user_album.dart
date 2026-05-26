/// Junction table model tracking which users own which albums.
/// Maps to the `user_albums` table in Supabase.
class UserAlbum {
  final String id;
  final String userId;
  final String albumId;
  final DateTime createdAt;

  const UserAlbum({
    required this.id,
    required this.userId,
    required this.albumId,
    required this.createdAt,
  });

  factory UserAlbum.fromJson(Map<String, dynamic> json) {
    return UserAlbum(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      albumId: json['album_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is UserAlbum && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
