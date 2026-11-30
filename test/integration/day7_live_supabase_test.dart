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
    'Live Supabase Day 7: Sweet Jar CRUD, author-only RLS, Realtime, and cleanup',
    () async {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final clientA = _createTestClient();
      final clientB = _createTestClient();

      const password = 'BetweenUs_QA_2026!';
      final emailA = 'qa.day7.a.$ts@gmail.com';
      final emailB = 'qa.day7.b.$ts@gmail.com';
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
          'display_name': 'Mohamed D7',
          'avatar_type': 'boy',
        });
        await clientB.from('profiles').upsert({
          'id': userB.id,
          'display_name': 'Tasbeeh D7',
          'avatar_type': 'girl',
        });

        final coupleId = await clientA.rpc(
          'create_couple',
          params: {'member_one_id': userA.id, 'welcome_message': 'Welcome D7'},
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

        // Subscribe clientB to sweet_jar_notes Realtime
        final realtimeCompleter = Completer<void>();
        final subscribed = Completer<void>();
        clientB.realtime.setAuth(clientB.auth.currentSession!.accessToken);
        channelB = clientB
            .channel('qa_day7_jar_$coupleId')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'sweet_jar_notes',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'couple_id',
                value: coupleId,
              ),
              callback: (_) {
                if (!realtimeCompleter.isCompleted) {
                  realtimeCompleter.complete();
                }
              },
            )
            .subscribe((status, [err]) {
          if (status == RealtimeSubscribeStatus.subscribed &&
              !subscribed.isCompleted) {
            subscribed.complete();
          }
        });
        await subscribed.future.timeout(const Duration(seconds: 15));

        // 1. Author A creates a Sweet Jar note -> Partner B receives Realtime
        final created = await clientA
            .from('sweet_jar_notes')
            .insert({
              'couple_id': coupleId,
              'author_id': userA.id,
              'category': 'miss_me',
              'content': 'Day 7 live jar note',
            })
            .select()
            .single();
        final noteId = created['id'] as String;
        await realtimeCompleter.future.timeout(const Duration(seconds: 15));

        final bVisible = await clientB
            .from('sweet_jar_notes')
            .select()
            .eq('id', noteId)
            .single();
        expect(bVisible['content'], 'Day 7 live jar note');

        // 2. Partner B cannot update or delete Author A's note (0 rows affected via RLS)
        final bUpdated = await clientB
            .from('sweet_jar_notes')
            .update({'content': 'Hijacked'})
            .eq('id', noteId)
            .select();
        expect(bUpdated, isEmpty);

        final bDeleted = await clientB
            .from('sweet_jar_notes')
            .delete()
            .eq('id', noteId)
            .select();
        expect(bDeleted, isEmpty);

        // 3. Author A can update and delete own note
        final aUpdated = await clientA
            .from('sweet_jar_notes')
            .update({'content': 'Updated jar note', 'category': 'morning'})
            .eq('id', noteId)
            .select()
            .single();
        expect(aUpdated['content'], 'Updated jar note');
        expect(aUpdated['category'], 'morning');

        await clientA.from('sweet_jar_notes').delete().eq('id', noteId);
        final afterDelete = await clientA
            .from('sweet_jar_notes')
            .select()
            .eq('couple_id', coupleId);
        expect(afterDelete, isEmpty);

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
    timeout: const Timeout(Duration(seconds: 90)),
    skip: skipReason,
  );
}
