import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/interaction_types.dart';
import '../../core/errors/exceptions.dart';
import '../models/interaction_model.dart';

class InteractionsRepository {
  InteractionsRepository(this._client);

  final SupabaseClient _client;

  Future<List<CoupleInteraction>> fetchRecentInteractions(
    String coupleId, {
    int limit = 25,
  }) async {
    try {
      final rows = await _client
          .from('interactions')
          .select()
          .eq('couple_id', coupleId)
          .order('created_at', ascending: false)
          .limit(limit);
      return (rows as List<dynamic>)
          .map((e) => CoupleInteraction.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<CoupleInteraction> sendInteraction({
    required String coupleId,
    required String receiverId,
    required InteractionType type,
    KissVariant? variant,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw CoupleException('Not signed in');
    }

    try {
      final payload = <String, dynamic>{
        'couple_id': coupleId,
        'sender_id': user.id,
        'receiver_id': receiverId,
        'interaction_type': type.id,
      };
      if (type == InteractionType.kiss && variant != null) {
        payload['variant'] = variant.id;
      }
      final row = await _client
          .from('interactions')
          .insert(payload)
          .select()
          .single();
      return CoupleInteraction.fromJson(row);
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  /// Marks `viewed_at` once (no-op if already marked).
  Future<void> markViewed(String interactionId) async {
    try {
      await _client
          .from('interactions')
          .update({'viewed_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', interactionId)
          .isFilter('viewed_at', null);
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  /// Responds to a pending interaction request (`accepted` or `rejected`).
  /// Idempotent on the client via `.eq('status', 'sent')`; DB trigger enforces
  /// receiver-only, 24h expiry, and write-once `responded_at`.
  Future<void> respondToInteraction({
    required String interactionId,
    required InteractionRequestStatus status,
  }) async {
    if (status == InteractionRequestStatus.sent) {
      throw ArgumentError.value(status, 'status', 'Must be accepted or rejected');
    }
    final user = _client.auth.currentUser;
    if (user == null) {
      throw CoupleException('Not signed in');
    }

    try {
      await _client
          .from('interactions')
          .update({
            'status': status.id,
            'responded_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', interactionId)
          .eq('receiver_id', user.id)
          .eq('status', InteractionRequestStatus.sent.id);
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  RealtimeChannel subscribeToInteractions({
    required String coupleId,
    required void Function() onChanged,
  }) {
    final accessToken = _client.auth.currentSession?.accessToken;
    if (accessToken != null) {
      _client.realtime.setAuth(accessToken);
    }
    return _client
        .channel('couple_interactions_$coupleId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'interactions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'couple_id',
            value: coupleId,
          ),
          callback: (_) => onChanged(),
        )
        .subscribe();
  }

  Future<void> unsubscribeChannel(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
