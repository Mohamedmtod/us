import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/exceptions.dart';
import '../models/message_model.dart';

class MessagesRepository {
  MessagesRepository(this._client);

  final SupabaseClient _client;

  Future<List<LittleNote>> fetchRecentNotes(
    String coupleId, {
    int limit = 25,
  }) async {
    try {
      final rows = await _client
          .from('messages')
          .select()
          .eq('couple_id', coupleId)
          .order('created_at', ascending: false)
          .limit(limit);
      return (rows as List<dynamic>)
          .map((e) => LittleNote.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<LittleNote> sendNote({
    required String coupleId,
    required String content,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw CoupleException('Not signed in');
    }
    final trimmed = content.trim();
    if (trimmed.isEmpty || trimmed.length > LittleNote.maxChars) {
      throw CoupleException(
        'Note must be between 1 and ${LittleNote.maxChars} characters',
      );
    }

    try {
      final row = await _client
          .from('messages')
          .insert({
            'couple_id': coupleId,
            'sender_id': user.id,
            'content': trimmed,
          })
          .select()
          .single();
      return LittleNote.fromJson(row);
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  RealtimeChannel subscribeToNotes({
    required String coupleId,
    required void Function() onChanged,
  }) {
    final accessToken = _client.auth.currentSession?.accessToken;
    if (accessToken != null) {
      _client.realtime.setAuth(accessToken);
    }
    return _client
        .channel('couple_messages_$coupleId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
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
