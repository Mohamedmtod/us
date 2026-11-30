import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/activity_ids.dart';
import '../../core/constants/availability_ids.dart';
import '../../core/constants/mood_ids.dart';
import '../../core/constants/quick_presets.dart';
import '../../core/utils/expiration_helper.dart';
import '../models/status_model.dart';

class StatusRepository {
  StatusRepository(this._client);

  final SupabaseClient _client;

  Future<UserStatus?> fetchMyStatus(String userId) async {
    final row = await _client
        .from('user_statuses')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    if (row == null) return null;
    return UserStatus.fromJson(row);
  }

  /// Uses `get_partner_status` RPC so ADR-ENV-07 redaction is enforced by DB.
  Future<UserStatus?> fetchPartnerStatus() async {
    final rows = await _client.rpc('get_partner_status') as List<dynamic>;
    if (rows.isEmpty) return null;
    return UserStatus.fromJson(rows.first as Map<String, dynamic>);
  }

  Future<UserStatus> updateActivity({
    required ActivityId activity,
    DateTime? expiresAt,
  }) async {
    final effectiveExpiry =
        expiresAt ?? ExpirationHelper.computeExpiresAt(activity);
    final row = await _client.rpc(
      'upsert_my_status',
      params: {
        'p_activity_id': activity.id,
        'p_activity_expires_at': effectiveExpiry?.toUtc().toIso8601String(),
        'p_clear_expiry': effectiveExpiry == null,
      },
    );
    return UserStatus.fromJson(row as Map<String, dynamic>);
  }

  Future<UserStatus> updateMood(MoodId mood) async {
    final row = await _client.rpc(
      'upsert_my_status',
      params: {'p_mood_id': mood.id},
    );
    return UserStatus.fromJson(row as Map<String, dynamic>);
  }

  Future<UserStatus> updateAvailability(AvailabilityId availability) async {
    final row = await _client.rpc(
      'upsert_my_status',
      params: {'p_availability_id': availability.id},
    );
    return UserStatus.fromJson(row as Map<String, dynamic>);
  }

  Future<UserStatus> applyPreset(QuickPresetId preset) async {
    final expiresAt = ExpirationHelper.computeExpiresAt(preset.activity);
    final row = await _client.rpc(
      'upsert_my_status',
      params: {
        'p_activity_id': preset.activity.id,
        'p_mood_id': preset.mood.id,
        'p_availability_id': preset.availability.id,
        'p_activity_expires_at': expiresAt?.toUtc().toIso8601String(),
        'p_clear_expiry': expiresAt == null,
      },
    );
    return UserStatus.fromJson(row as Map<String, dynamic>);
  }

  Future<UserStatus> syncFullStatus(UserStatus status) async {
    final row = await _client.rpc(
      'upsert_my_status',
      params: {
        'p_activity_id': status.activityId.id,
        'p_mood_id': status.moodId.id,
        'p_availability_id': status.availabilityId.id,
        'p_activity_expires_at':
            status.activityExpiresAt?.toUtc().toIso8601String(),
        'p_clear_expiry': status.activityExpiresAt == null,
      },
    );
    return UserStatus.fromJson(row as Map<String, dynamic>);
  }

  RealtimeChannel subscribeToPartnerChanges({
    required String coupleId,
    String? partnerUserId,
    required void Function() onStatusChanged,
  }) {
    final accessToken = _client.auth.currentSession?.accessToken;
    if (accessToken != null) {
      _client.realtime.setAuth(accessToken);
    }

    final channel = _client.channel('couple_status_$coupleId').onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'user_statuses',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'couple_id',
            value: coupleId,
          ),
          callback: (_) => onStatusChanged(),
        );

    if (partnerUserId != null && partnerUserId.isNotEmpty) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'profiles',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'id',
          value: partnerUserId,
        ),
        callback: (_) => onStatusChanged(),
      );
    }

    return channel.subscribe();
  }

  Future<void> unsubscribeChannel(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
