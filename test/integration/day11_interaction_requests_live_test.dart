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
      autoRefreshToken: false,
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
    'Live Supabase Day 11: interaction request lifecycle, RLS, trigger & concurrency',
    () async {
      final clientA = _createTestClient();
      final clientB = _createTestClient();
      final clientC = _createTestClient();

      final stamp = DateTime.now().millisecondsSinceEpoch;
      final emailA = 'day11_a_$stamp@example.com';
      final emailB = 'day11_b_$stamp@example.com';
      final emailC = 'day11_c_$stamp@example.com';
      const password = 'TestPassword123!';

      try {
        final authA = await clientA.auth.signUp(email: emailA, password: password);
        final authB = await clientB.auth.signUp(email: emailB, password: password);
        final authC = await clientC.auth.signUp(email: emailC, password: password);
        final uidA = authA.user!.id;
        final uidB = authB.user!.id;

        await clientA.from('profiles').insert({
          'id': uidA,
          'display_name': 'Day11A',
          'avatar_type': 'boy',
        });
        await clientB.from('profiles').insert({
          'id': uidB,
          'display_name': 'Day11B',
          'avatar_type': 'girl',
        });
        await clientC.from('profiles').insert({
          'id': authC.user!.id,
          'display_name': 'Day11C',
          'avatar_type': 'boy',
        });

        final coupleId = await clientA.rpc(
          'create_couple',
          params: {'member_one_id': uidA, 'welcome_message': 'Welcome D11'},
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
            'member_two_id': uidB,
          },
        );

        // 1. Sender creates kiss (cheek) -> status='sent', responded_at=null
        final kissRow = await clientA
            .from('interactions')
            .insert({
              'couple_id': coupleId,
              'sender_id': uidA,
              'receiver_id': uidB,
              'interaction_type': 'kiss',
              'variant': 'cheek',
            })
            .select()
            .single();

        expect(kissRow['status'], 'sent');
        expect(kissRow['responded_at'], isNull);
        expect(kissRow['variant'], 'cheek');
        final kissId = kissRow['id'] as String;

        // 2. 3rd party cannot read the interaction row (RLS)
        final cRows = await clientC
            .from('interactions')
            .select()
            .eq('id', kissId);
        expect(cRows, isEmpty);

        // 3. Sender cannot change status (RLS)
        final senderUpdate = await clientA
            .from('interactions')
            .update({'status': 'accepted'})
            .eq('id', kissId)
            .select();
        expect(senderUpdate, isEmpty);

        // 4. Receiver accepts -> status='accepted', responded_at set by trigger
        final accepted = await clientB
            .from('interactions')
            .update({'status': 'accepted'})
            .eq('id', kissId)
            .eq('receiver_id', uidB)
            .eq('status', 'sent')
            .select()
            .single();
        expect(accepted['status'], 'accepted');
        expect(accepted['responded_at'], isNotNull);

        // 5. Re-responding to already responded row fails cleanly
        await expectLater(
          () => clientB
              .from('interactions')
              .update({'status': 'rejected'})
              .eq('id', kissId)
              .select(),
          throwsA(isA<PostgrestException>()),
        );

        // 6. Modifying responded_at after set fails cleanly
        await expectLater(
          () => clientB
              .from('interactions')
              .update({'responded_at': DateTime.now().toUtc().toIso8601String()})
              .eq('id', kissId)
              .select(),
          throwsA(isA<PostgrestException>()),
        );

        // 7. Responding to non-requestable type ('cheer_up') fails cleanly
        final cheerRow = await clientA
            .from('interactions')
            .insert({
              'couple_id': coupleId,
              'sender_id': uidA,
              'receiver_id': uidB,
              'interaction_type': 'cheer_up',
            })
            .select()
            .single();
        await expectLater(
          () => clientB
              .from('interactions')
              .update({'status': 'accepted'})
              .eq('id', cheerRow['id'] as String)
              .select(),
          throwsA(isA<PostgrestException>()),
        );

        // 8. Concurrency on hug request: one succeeds, second gets 0 rows / rejected
        final hugRow = await clientA
            .from('interactions')
            .insert({
              'couple_id': coupleId,
              'sender_id': uidA,
              'receiver_id': uidB,
              'interaction_type': 'hug',
            })
            .select()
            .single();
        final hugId = hugRow['id'] as String;

        final results = await Future.wait([
          clientB
              .from('interactions')
              .update({'status': 'accepted'})
              .eq('id', hugId)
              .eq('receiver_id', uidB)
              .eq('status', 'sent')
              .select(),
          clientB
              .from('interactions')
              .update({'status': 'rejected'})
              .eq('id', hugId)
              .eq('receiver_id', uidB)
              .eq('status', 'sent')
              .select(),
        ]);

        final updatedCounts =
            results.where((r) => (r as List).isNotEmpty).length;
        expect(updatedCounts, 1);
      } finally {
        await clientA.auth.signOut();
        await clientB.auth.signOut();
        await clientC.auth.signOut();
        await clientA.dispose();
        await clientB.dispose();
        await clientC.dispose();
      }
    },
    skip: skipReason,
  );
}
