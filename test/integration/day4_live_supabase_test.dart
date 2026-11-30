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
    'Live Supabase Day 4: welcome seen guard, 10s rate limits, Realtime messages & interactions',
    () async {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final clientA = _createTestClient();
      final clientB = _createTestClient();

      const password = 'BetweenUs_QA_2026!';
      final emailA = 'qa.day4.a.$ts@gmail.com';
      final emailB = 'qa.day4.b.$ts@gmail.com';
      RealtimeChannel? channelB;

      try {
        final authA = await clientA.auth.signUp(email: emailA, password: password);
        expect(authA.session, isNotNull);
        final userA = authA.user!;

        final authB = await clientB.auth.signUp(email: emailB, password: password);
        expect(authB.session, isNotNull);
        final userB = authB.user!;

        await clientA.from('profiles').upsert({
          'id': userA.id,
          'display_name': 'Mohamed D4',
          'avatar_type': 'boy',
        });
        await clientB.from('profiles').upsert({
          'id': userB.id,
          'display_name': 'Tasbeeh D4',
          'avatar_type': 'girl',
        });

        final coupleId = await clientA.rpc(
          'create_couple',
          params: {'member_one_id': userA.id, 'welcome_message': 'Welcome D4'},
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

        // 1. Only member_two can mark welcome seen; member_one is rejected
        await expectLater(
          () => clientA.rpc('mark_welcome_seen', params: {'couple_id': coupleId}),
          throwsA(isA<PostgrestException>()),
        );
        final firstSeen = await clientB.rpc(
          'mark_welcome_seen',
          params: {'couple_id': coupleId},
        ) as String;
        final secondSeen = await clientB.rpc(
          'mark_welcome_seen',
          params: {'couple_id': coupleId},
        ) as String;
        expect(secondSeen, firstSeen);

        // 2. Realtime subscription for messages & interactions on B
        final msgCompleter = Completer<Map<String, dynamic>>();
        final intCompleter = Completer<Map<String, dynamic>>();
        final subscribed = Completer<void>();

        clientB.realtime.setAuth(authB.session!.accessToken);
        channelB = clientB.channel('qa_d4_$coupleId')
          ..onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'messages',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'couple_id',
              value: coupleId,
            ),
            callback: (payload) {
              if (!msgCompleter.isCompleted) {
                msgCompleter.complete(payload.newRecord);
              }
            },
          )
          ..onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'interactions',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'couple_id',
              value: coupleId,
            ),
            callback: (payload) {
              if (!intCompleter.isCompleted) {
                intCompleter.complete(payload.newRecord);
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

        // 3. Message send + Realtime + 10s rate limit check
        await clientA.from('messages').insert({
          'couple_id': coupleId,
          'sender_id': userA.id,
          'content': 'صباح الخير 🤍',
        });
        final msgRecord =
            await msgCompleter.future.timeout(const Duration(seconds: 15));
        expect(msgRecord['content'], 'صباح الخير 🤍');

        await expectLater(
          () => clientA.from('messages').insert({
            'couple_id': coupleId,
            'sender_id': userA.id,
            'content': 'Too fast',
          }),
          throwsA(isA<PostgrestException>()),
        );

        // 4. Interaction send + Realtime + 10s same-type rate limit + viewed_at + reply back
        await clientA.from('interactions').insert({
          'couple_id': coupleId,
          'sender_id': userA.id,
          'receiver_id': userB.id,
          'interaction_type': 'hug',
        });
        final intRecord =
            await intCompleter.future.timeout(const Duration(seconds: 15));
        expect(intRecord['interaction_type'], 'hug');

        await expectLater(
          () => clientA.from('interactions').insert({
            'couple_id': coupleId,
            'sender_id': userA.id,
            'receiver_id': userB.id,
            'interaction_type': 'hug',
          }),
          throwsA(isA<PostgrestException>()),
        );

        // Mark viewed & send back hug from B -> A
        await clientB
            .from('interactions')
            .update({'viewed_at': DateTime.now().toUtc().toIso8601String()})
            .eq('id', intRecord['id'] as String);
        await clientB.from('interactions').insert({
          'couple_id': coupleId,
          'sender_id': userB.id,
          'receiver_id': userA.id,
          'interaction_type': 'hug',
        });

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
    },
    skip: skipReason,
  );
}
