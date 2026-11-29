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
    'Live Supabase: connection works and anon access to RLS tables and RPCs is rejected',
    () async {
      final client = SupabaseClient(
        EnvConfig.supabaseUrl,
        EnvConfig.supabaseAnonKey,
        authOptions: AuthClientOptions(
          pkceAsyncStorage: _MemoryGotrueStorage(),
        ),
      );

      try {
        // Anon cannot read any rows from RLS-protected tables (returns empty)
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

        // Anon cannot insert into RLS-protected tables
        await expectLater(
          () => client.from('profiles').insert({
            'id': '00000000-0000-0000-0000-000000000000',
            'display_name': 'Anon',
            'avatar_type': 'boy',
          }),
          throwsA(isA<PostgrestException>()),
        );

        // Anon cannot execute SECURITY DEFINER pairing/account RPCs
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

        await expectLater(
          () => client.rpc(
            'redeem_invite_code',
            params: {
              'invite_code': 'TEST1234',
              'member_two_id': '00000000-0000-0000-0000-000000000000',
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
}
