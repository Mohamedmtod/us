import 'dart:math' as math;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/sweet_jar_categories.dart';
import '../../core/errors/exceptions.dart';
import '../models/sweet_jar_note_model.dart';

/// Pure random draw helper that avoids returning [lastDrawnId] whenever more
/// than one matching note exists.
class SweetJarDrawHelper {
  SweetJarDrawHelper._();

  static SweetJarNote? drawRandomNote({
    required List<SweetJarNote> notes,
    SweetJarCategory? categoryFilter,
    String? lastDrawnId,
    math.Random? random,
  }) {
    final pool = categoryFilter == null
        ? List<SweetJarNote>.from(notes)
        : notes.where((n) => n.category == categoryFilter).toList();
    if (pool.isEmpty) return null;
    if (pool.length == 1) return pool.first;

    final candidates = lastDrawnId == null
        ? pool
        : pool.where((n) => n.id != lastDrawnId).toList();
    final effectivePool = candidates.isEmpty ? pool : candidates;
    final rng = random ?? math.Random();
    return effectivePool[rng.nextInt(effectivePool.length)];
  }
}

class SweetJarRepository {
  SweetJarRepository(this._client);

  final SupabaseClient _client;

  Future<List<SweetJarNote>> fetchNotes(String coupleId) async {
    try {
      final rows = await _client
          .from('sweet_jar_notes')
          .select()
          .eq('couple_id', coupleId)
          .order('created_at', ascending: false);
      return (rows as List<dynamic>)
          .map((e) => SweetJarNote.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<SweetJarNote> createNote({
    required String coupleId,
    required SweetJarCategory category,
    required String content,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw CoupleException('Not signed in');
    }
    final trimmed = content.trim();
    if (trimmed.isEmpty || trimmed.length > SweetJarNote.maxChars) {
      throw CoupleException(
        'Note must be between 1 and ${SweetJarNote.maxChars} characters.',
      );
    }

    try {
      final row = await _client
          .from('sweet_jar_notes')
          .insert({
            'couple_id': coupleId,
            'author_id': user.id,
            'category': category.id,
            'content': trimmed,
          })
          .select()
          .single();
      return SweetJarNote.fromJson(row);
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<SweetJarNote> updateNote({
    required String noteId,
    required SweetJarCategory category,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || trimmed.length > SweetJarNote.maxChars) {
      throw CoupleException(
        'Note must be between 1 and ${SweetJarNote.maxChars} characters.',
      );
    }

    try {
      final row = await _client
          .from('sweet_jar_notes')
          .update({
            'category': category.id,
            'content': trimmed,
          })
          .eq('id', noteId)
          .select()
          .single();
      return SweetJarNote.fromJson(row);
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<void> deleteNote(String noteId) async {
    try {
      await _client.from('sweet_jar_notes').delete().eq('id', noteId);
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
        .channel('sweet_jar_$coupleId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'sweet_jar_notes',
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
