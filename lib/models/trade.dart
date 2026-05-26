class Trade {
  final String id;
  final String initiatorId;
  final String? receiverId;
  final String initiatorAlbumId;
  final String? receiverAlbumId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Trade({
    required this.id,
    required this.initiatorId,
    this.receiverId,
    required this.initiatorAlbumId,
    this.receiverAlbumId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Trade.fromJson(Map<String, dynamic> json) {
    return Trade(
      id: json['id'] as String,
      initiatorId: json['initiator_id'] as String,
      receiverId: json['receiver_id'] as String?,
      initiatorAlbumId: json['initiator_album_id'] as String,
      receiverAlbumId: json['receiver_album_id'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

class TradeItem {
  final String id;
  final String tradeId;
  final String userId;
  final String stickerId;
  final int count;

  const TradeItem({
    required this.id,
    required this.tradeId,
    required this.userId,
    required this.stickerId,
    required this.count,
  });

  factory TradeItem.fromJson(Map<String, dynamic> json) {
    return TradeItem(
      id: json['id'] as String,
      tradeId: json['trade_id'] as String,
      userId: json['user_id'] as String,
      stickerId: json['sticker_id'] as String,
      count: json['count'] as int? ?? 1,
    );
  }
}
