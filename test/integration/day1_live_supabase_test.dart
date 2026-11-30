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
    'Live Supabase: anon RLS/RPC rejection',
    () async {
      final client = _createTestClient();
      try {
        for (final table in [
          'profiles',
          'couples',
          'user_statuses',
          'messages',
          'interactions',
          'sweet_jar_notes',
          'notification_preferences',
          'device_tokens',
        ]) {
          final rows = await client.from(table).select().limit(1);
          expect(rows, isEmpty, reason: 'RLS must hide $table rows from anon');
        }

        await expectLater(
          () => client.from('profiles').insert({
            'id': '00000000-0000-0000-0000-000000000000',
            'display_name': 'Anon',
            'avatar_type': 'boy',
          }),
          throwsA(isA<PostgrestException>()),
        );

        await expectLater(
          () => client.rpc(
            'create_couple',
            params: {
              'member_one_id': '00000000-0000-0000-0000-000000000000',
              'welcome_message': null,
            },
          ),
          throwsA(isA<PostgrestException>()),
        );
      } finally {
        await client.dispose();
      }
    },
    skip: skipReason,
  );

  test(
    'Live Supabase: 2-account signup, profile, pairing, 3rd-member & RLS rejection, cleanup',
    () async {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final clientA = _createTestClient();
      final clientB = _createTestClient();
      final clientC = _createTestClient();

      const password = 'BetweenUs_QA_2026!';
      final emailA = 'qa.day1.a.$ts@gmail.com';
      final emailB = 'qa.day1.b.$ts@gmail.com';
      final emailC = 'qa.day1.c.$ts@gmail.com';

      try {
        final authA = await clientA.auth.signUp(
          email: emailA,
          password: password,
        );
        expect(
          authA.session,
          isNotNull,
          reason:
              'Confirm email must be disabled for automated 2-account E2E test',
        );
        final userA = authA.user!;

        final authB = await clientB.auth.signUp(
          email: emailB,
          password: password,
        );
        expect(authB.session, isNotNull);
        final userB = authB.user!;

        final authC = await clientC.auth.signUp(
          email: emailC,
          password: password,
        );
        expect(authC.session, isNotNull);
        final userC = authC.user!;

        await clientA.from('profiles').upsert({
          'id': userA.id,
          'display_name': 'Mohamed QA',
          'avatar_type': 'boy',
          'birth_date': '2000-05-15',
        });
        await clientB.from('profiles').upsert({
          'id': userB.id,
          'display_name': 'Tasbeeh QA',
          'avatar_type': 'girl',
          'birth_date': null,
        });
        await clientC.from('profiles').upsert({
          'id': userC.id,
          'display_name': 'Intruder QA',
          'avatar_type': 'boy',
        });

        // Account A creates couple & receives single-use invite code
        final coupleId = await clientA.rpc(
          'create_couple',
          params: {
            'member_one_id': userA.id,
            'welcome_message': 'Welcome Tasbeeh!',
          },
        ) as String;
        expect(coupleId, isNotEmpty);

        final coupleRow = await clientA
            .from('couples')
            .select()
            .eq('id', coupleId)
            .single();
        final inviteCode = coupleRow['invite_code'] as String?;
        expect(inviteCode, isNotNull);

        // Account B redeems invite code
        final redeemedCoupleId = await clientB.rpc(
          'redeem_invite_code',
          params: {
            'invite_code': inviteCode!,
            'member_two_id': userB.id,
          },
        ) as String;
        expect(redeemedCoupleId, coupleId);

        // Account C attempts 3rd-member join -> must fail
        await expectLater(
          () => clientC.rpc(
            'redeem_invite_code',
            params: {
              'invite_code': inviteCode,
              'member_two_id': userC.id,
            },
          ),
          throwsA(isA<PostgrestException>()),
        );

        // Account C attempts unauthorized RLS reads -> blocked
        final cReadCouples =
            await clientC.from('couples').select().eq('id', coupleId);
        expect(cReadCouples, isEmpty);

        final cReadProfileA =
            await clientC.from('profiles').select().eq('id', userA.id);
        expect(cReadProfileA, isEmpty);

        // Unpair couple & verify clean removal
        await clientA.rpc('unpair_couple', params: {'couple_id': coupleId});
        final afterUnpair =
            await clientA.from('couples').select().eq('id', coupleId);
        expect(afterUnpair, isEmpty);
      } finally {
        for (final c in [clientA, clientB, clientC]) {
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
