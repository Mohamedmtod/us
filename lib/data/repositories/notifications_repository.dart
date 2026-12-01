import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/exceptions.dart';
import '../models/notification_preferences_model.dart';

class NotificationsRepository {
  NotificationsRepository(this._client);

  final SupabaseClient _client;

  Future<NotificationPreferences> fetchPreferences(String userId) async {
    try {
      final row = await _client
          .from('notification_preferences')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (row == null) {
        return NotificationPreferences.defaultsFor(userId);
      }
      return NotificationPreferences.fromJson(row);
    } on PostgrestException catch (e) {
      throw RLSException(e.message);
    }
  }

  Future<NotificationPreferences> upsertPreferences(
    NotificationPreferences prefs,
  ) async {
    try {
      final row = await _client
          .from('notification_preferences')
          .upsert(prefs.toUpsertJson())
          .select()
          .single();
      return NotificationPreferences.fromJson(row);
    } on PostgrestException catch (e) {
      throw RLSException(e.message);
    }
  }

  Future<void> upsertDeviceToken({
    required String userId,
    required String platform,
    required String token,
  }) async {
    final cleanToken = token.trim();
    if (cleanToken.isEmpty) return;
    try {
      await _client.from('device_tokens').upsert(
        {
          'user_id': userId,
          'platform': platform,
          'token': cleanToken,
        },
        onConflict: 'user_id,platform,token',
      );
    } on PostgrestException catch (e) {
      throw RLSException(e.message);
    }
  }

  Future<void> dispatchPush(String eventType) async {
    try {
      await _client.functions.invoke(
        'push-dispatch',
        body: {'event_type': eventType},
      );
    } catch (_) {
      // Push dispatch is best-effort; Realtime & In-App delivery remain primary.
    }
  }
}
