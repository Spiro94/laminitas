import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/trade.dart';
import '../providers/supabase_provider.dart';

class TradeService {
  final SupabaseClient _client;
  const TradeService(this._client);

  Future<Trade> createTrade({
    required String initiatorId,
    required String initiatorAlbumId,
    String? receiverId,
  }) async {
    final response = await _client.from('trades').insert({
      'initiator_id': initiatorId,
      'initiator_album_id': initiatorAlbumId,
      'receiver_id': receiverId,
      'status': 'pending',
    }).select().single();

    return Trade.fromJson(response);
  }

  Future<void> addTradeItem({
    required String tradeId,
    required String userId,
    required String stickerId,
    int count = 1,
  }) async {
    await _client.from('trade_items').insert({
      'trade_id': tradeId,
      'user_id': userId,
      'sticker_id': stickerId,
      'count': count,
    });
  }

  Future<void> confirmTrade(String tradeId, String receiverId, String receiverAlbumId) async {
    // 1. Update trade status and receiver info
    await _client.from('trades').update({
      'status': 'completed',
      'receiver_id': receiverId,
      'receiver_album_id': receiverAlbumId,
    }).eq('id', tradeId);

    // 2. Perform the sticker exchange in the database
    // This would typically be a database function or transaction
    // For MVP, we'll assume the client-side logic triggers necessary updates
    // or we use a Supabase RPC.
  }
}

final tradeServiceProvider = Provider<TradeService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return TradeService(client);
});
