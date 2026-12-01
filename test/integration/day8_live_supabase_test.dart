import 'dart:io';

import 'package:between_us/env_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MemoryGotrueStorage extends GotrueAsyncStorage {
  final Map<String, String> _store = {};

  @override
  Future<String?> getItem({required String key}) async => _store[key];

  @override
  Future<void> removeItem({required String key}) async => _store.remove(key);

  @override
  Future<void> setItem({required String key, required String value}) async =>
      _store[key] = value;
}

SupabaseClient _createTestClient() {
  return SupabaseClient(
    EnvConfig.supabaseUrl,
    EnvConfig.supabaseAnonKey,
    authOptions: AuthClientOptions(
      pkceAsyncStorage: _MemoryGotrueStorage(),
    ),
  );
}

void main() {
  final skipReason = EnvConfig.isConfigured
      ? null
      : 'Requires --dart-define-from-file=.env for live Supabase verification';

  HttpOverrides? previousHttpOverrides;

  setUpAll(() {
    previousHttpOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
  });

  tearDownAll(() {
    HttpOverrides.global = previousHttpOverrides;
  });

  test(
    'Live Supabase Day 8: notification_preferences, device_tokens RLS, hide_activity DB redaction & push-dispatch',
    () async {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final clientA = _createTestClient();
      final clientB = _createTestClient();

      const password = 'BetweenUs_QA_2026!';
      final emailA = 'qa.day8.a.$ts@gmail.com';
      final emailB = 'qa.day8.b.$ts@gmail.com';

      try {
        final authA = await clientA.auth.signUp(email: emailA, password: password);
        expect(authA.session, isNotNull);
        final userA = authA.user!;

        final authB = await clientB.auth.signUp(email: emailB, password: password);
        expect(authB.session, isNotNull);
        final userB = authB.user!;

        await clientA.from('profiles').upsert({
          'id': userA.id,
          'display_name': 'Mohamed D8',
          'avatar_type': 'boy',
        });
        await clientB.from('profiles').upsert({
          'id': userB.id,
          'display_name': 'Tasbeeh D8',
          'avatar_type': 'girl',
        });

        final coupleId = await clientA.rpc(
          'create_couple',
          params: {'member_one_id': userA.id, 'welcome_message': 'Welcome D8'},
        ) as String;
        final coupleRow = await clientA
            .from('couples')
            .select()
            .eq('id', coupleId)
            .single();
        await clientB.rpc(
          'redeem_invite_code',
          params: {
            'invite_code': coupleRow['invite_code'] as String,
            'member_two_id': userB.id,
          },
        );

        // 1. notification_preferences CRUD & RLS isolation
        await clientB.from('notification_preferences').upsert({
          'user_id': userB.id,
          'notes_enabled': false,
          'interactions_enabled': true,
          'status_notifications_enabled': true,
        });
        final ownPrefs = await clientB
            .from('notification_preferences')
            .select()
            .eq('user_id', userB.id)
            .single();
        expect(ownPrefs['notes_enabled'], isFalse);
        expect(ownPrefs['status_notifications_enabled'], isTrue);

        // Client A cannot read client B's notification_preferences
        final crossPrefs = await clientA
            .from('notification_preferences')
            .select()
            .eq('user_id', userB.id);
        expect(crossPrefs, isEmpty);

        // 2. device_tokens upsert & RLS isolation
        await clientB.from('device_tokens').upsert(
          {
            'user_id': userB.id,
            'platform': 'android',
            'token': 'qa_dummy_fcm_token_$ts',
          },
          onConflict: 'user_id,platform,token',
        );
        final crossTokens = await clientA
            .from('device_tokens')
            .select()
            .eq('user_id', userB.id);
        expect(crossTokens, isEmpty);

        // 3. hide_activity DB-level redaction (ADR-ENV-07)
        await clientA.rpc(
          'upsert_my_status',
          params: {
            'p_activity_id': 'studying',
            'p_mood_id': 'happy',
            'p_availability_id': 'available',
          },
        );
        await clientA
            .from('profiles')
            .update({'hide_activity': true})
            .eq('id', userA.id);

        final redactedRows =
            await clientB.rpc('get_partner_status') as List<dynamic>;
        expect(redactedRows.length, 1);
        final redacted = redactedRows.first as Map<String, dynamic>;
        expect(redacted['activity_id'], 'relaxing');
        expect(redacted['activity_expires_at'], isNull);
        expect(redacted['mood_id'], 'happy');

        // Direct SELECT on user_statuses blocked while hide_activity = true
        final directHidden = await clientB
            .from('user_statuses')
            .select()
            .eq('user_id', userA.id);
        expect(directHidden, isEmpty);

        // Turning hide_activity off exposes actual studying status
        await clientA
            .from('profiles')
            .update({'hide_activity': false})
            .eq('id', userA.id);
        final visibleRows =
            await clientB.rpc('get_partner_status') as List<dynamic>;
        expect((visibleRows.first as Map<String, dynamic>)['activity_id'],
            'studying');

        // 4. Deployed Edge Function push-dispatch checks partner preferences
        final disabledRes = await clientA.functions.invoke(
          'push-dispatch',
          body: {'event_type': 'note'},
        );
        expect(disabledRes.status, 200);
        final disabledMap = disabledRes.data as Map<String, dynamic>;
        expect(disabledMap['dispatched'], isFalse);
        expect(disabledMap['reason'], 'preference_disabled');

        // Re-enable notes -> invokes FCM v1 path cleanly (may return firebase_secret_missing or dispatched:false with dummy token)
        await clientB
            .from('notification_preferences')
            .update({'notes_enabled': true})
            .eq('user_id', userB.id);
        final enabledRes = await clientA.functions.invoke(
          'push-dispatch',
          body: {'event_type': 'note'},
        );
        expect(enabledRes.status, 200);
        final enabledMap = enabledRes.data as Map<String, dynamic>;
        // Print diagnostic so report states exact server secret status honestly
        // ignore: avoid_print
        print('push-dispatch live response with notes_enabled=true: $enabledMap');
        expect(enabledMap.containsKey('dispatched'), isTrue);
        // Day 9: the re-uploaded single-line secret must parse and reach FCM.
        expect(enabledMap['reason'], isNot('firebase_secret_missing'));
        expect(enabledMap['reason'], isNot('firebase_secret_invalid_format'));
        expect(enabledMap.containsKey('error'), isFalse);
        // The dummy token is rejected by FCM (failed_count), which proves
        // OAuth + FCM HTTP v1 reachability, NOT real notification delivery.
        expect(
          (enabledMap['sent_count'] as int? ?? 0) +
              (enabledMap['failed_count'] as int? ?? 0),
          greaterThan(0),
        );

        await clientA.rpc('unpair_couple', params: {'couple_id': coupleId});
      } finally {
        for (final c in [clientA, clientB]) {
          final u = c.auth.currentUser;
          if (u != null) {
            try {
              await c.rpc('delete_user_account', params: {'user_id': u.id});
            } catch (_) {}
          }
          await c.dispose();
        }
      }
    },
    timeout: const Timeout(Duration(seconds: 90)),
    skip: skipReason,
  );
}
