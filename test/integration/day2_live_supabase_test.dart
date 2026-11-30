import 'dart:async';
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
    authOptions: AuthClientOptions(pkceAsyncStorage: _MemoryGotrueStorage()),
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

  test('Live Supabase Day 2: partial updates, Realtime sync, and ADR-ENV-07 hide_activity redaction', () async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final clientA = _createTestClient();
    final clientB = _createTestClient();

    const password = 'BetweenUs_QA_2026!';
    final emailA = 'qa.day2.a.$ts@gmail.com';
    final emailB = 'qa.day2.b.$ts@gmail.com';
    RealtimeChannel? channelB;

    try {
      final authA = await clientA.auth.signUp(
        email: emailA,
        password: password,
      );
      expect(authA.session, isNotNull);
      final userA = authA.user!;

      final authB = await clientB.auth.signUp(
        email: emailB,
        password: password,
      );
      expect(authB.session, isNotNull);
      final userB = authB.user!;

      await clientA.from('profiles').upsert({
        'id': userA.id,
        'display_name': 'Mohamed D2',
        'avatar_type': 'boy',
      });
      await clientB.from('profiles').upsert({
        'id': userB.id,
        'display_name': 'Tasbeeh D2',
        'avatar_type': 'girl',
      });

      final coupleId = await clientA.rpc(
        'create_couple',
        params: {'member_one_id': userA.id, 'welcome_message': null},
      ) as String;
      final coupleRow = await clientA
          .from('couples')
          .select()
          .eq('id', coupleId)
          .single();
      final inviteCode = coupleRow['invite_code'] as String;

      await clientB.rpc(
        'redeem_invite_code',
        params: {'invite_code': inviteCode, 'member_two_id': userB.id},
      );

        // Subscribe B to Realtime user_statuses updates
        final realtimeCompleter = Completer<Map<String, dynamic>>();
        final subscribed = Completer<void>();
        clientB.realtime.setAuth(authB.session!.accessToken);
        channelB = clientB.channel('qa_d2_$coupleId')
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'user_statuses',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'couple_id',
              value: coupleId,
            ),
            callback: (payload) {
              if (payload.newRecord['user_id'] == userA.id &&
                  payload.newRecord['activity_id'] == 'studying' &&
                  !realtimeCompleter.isCompleted) {
                realtimeCompleter.complete(payload.newRecord);
              }
            },
          )
          ..subscribe((status, [error]) {
            if (status == RealtimeSubscribeStatus.subscribed &&
                !subscribed.isCompleted) {
              subscribed.complete();
            }
          },
        )
        ..subscribe((status, [error]) {
          if (status == RealtimeSubscribeStatus.subscribed &&
              !subscribed.isCompleted) {
            subscribed.complete();
          }
        });

      await subscribed.future.timeout(const Duration(seconds: 15));

      // 1. A sets Activity=studying, Mood=missing_you, Availability=reply_later
      final futureExp = DateTime.now()
          .toUtc()
          .add(const Duration(hours: 2))
          .toIso8601String();
      await clientA.rpc(
        'upsert_my_status',
        params: {
          'p_activity_id': 'studying',
          'p_mood_id': 'missing_you',
          'p_availability_id': 'reply_later',
          'p_activity_expires_at': futureExp,
        },
      );

      final rtRecord = await realtimeCompleter.future.timeout(
        const Duration(seconds: 15),
      );
      expect(rtRecord['activity_id'], 'studying');
      expect(rtRecord['mood_id'], 'missing_you');

      // 2. Partial update: A changes ONLY activity -> 'break'
      await clientA.rpc(
        'upsert_my_status',
        params: {
          'p_activity_id': 'break',
          'p_activity_expires_at': DateTime.now()
              .toUtc()
              .add(const Duration(minutes: 30))
              .toIso8601String(),
        },
      );

      final partnerRows =
          await clientB.rpc('get_partner_status') as List<dynamic>;
      expect(partnerRows, hasLength(1));
      final pStatus = partnerRows.first as Map<String, dynamic>;
      expect(pStatus['activity_id'], 'break');
      expect(pStatus['mood_id'], 'missing_you');
      expect(pStatus['availability_id'], 'reply_later');

      // 3. ADR-ENV-07: A enables hide_activity = true
      await clientA
          .from('profiles')
          .update({'hide_activity': true})
          .eq('id', userA.id);

      // Direct query on user_statuses by B MUST be blocked by RLS (empty)
      final directRows = await clientB
          .from('user_statuses')
          .select()
          .eq('user_id', userA.id);
      expect(directRows, isEmpty);

      // Redacted RPC MUST return 'relaxing' & null expiry while keeping mood/availability
      final redactedRows =
          await clientB.rpc('get_partner_status') as List<dynamic>;
      expect(redactedRows, hasLength(1));
      final redacted = redactedRows.first as Map<String, dynamic>;
      expect(redacted['activity_id'], 'relaxing');
      expect(redacted['activity_expires_at'], isNull);
      expect(redacted['mood_id'], 'missing_you');
      expect(redacted['availability_id'], 'reply_later');

      // 4. Turn hide_activity back off -> B sees real 'break' again
      await clientA
          .from('profiles')
          .update({'hide_activity': false})
          .eq('id', userA.id);
      final unredactedRows =
          await clientB.rpc('get_partner_status') as List<dynamic>;
      expect(
        (unredactedRows.first as Map<String, dynamic>)['activity_id'],
        'break',
      );

      await clientA.rpc('unpair_couple', params: {'couple_id': coupleId});
    } finally {
      if (channelB != null) {
        await clientB.removeChannel(channelB);
      }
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
  }, skip: skipReason);
}
