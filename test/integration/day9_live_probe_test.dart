import 'dart:io';

import 'package:between_us/env_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Day 9 two-device QA probe (opt-in, only for TEMPORARY test accounts).
///
/// Run with:
///   flutter test test/integration/day9_live_probe_test.dart \
///     --dart-define-from-file=.env \
///     --dart-define=PROBE_A_EMAIL=... --dart-define=PROBE_B_EMAIL=... \
///     --dart-define=PROBE_PASSWORD=... [--dart-define=PROBE_DISPATCH=note]
///
/// It reports (without printing full tokens) whether B has an Android FCM
/// token registered, and, if PROBE_DISPATCH is set, invokes `push-dispatch`
/// as A and prints the function's response.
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

SupabaseClient _client() => SupabaseClient(
      EnvConfig.supabaseUrl,
      EnvConfig.supabaseAnonKey,
      authOptions: AuthClientOptions(pkceAsyncStorage: _MemoryGotrueStorage()),
    );

String _mask(String token) => token.length <= 8
    ? '***'
    : '${token.substring(0, 6)}…(len=${token.length})';

void main() {
  const aEmail = String.fromEnvironment('PROBE_A_EMAIL');
  const bEmail = String.fromEnvironment('PROBE_B_EMAIL');
  const password = String.fromEnvironment('PROBE_PASSWORD');
  const dispatch = String.fromEnvironment('PROBE_DISPATCH');

  final skip = (!EnvConfig.isConfigured ||
          aEmail.isEmpty ||
          bEmail.isEmpty ||
          password.isEmpty)
      ? 'Opt-in probe: needs .env + PROBE_A_EMAIL/PROBE_B_EMAIL/PROBE_PASSWORD'
      : null;

  setUpAll(() => HttpOverrides.global = null);

  test('probe: B device_tokens + optional push-dispatch as A', () async {
    final a = _client();
    final b = _client();
    try {
      await a.auth.signInWithPassword(email: aEmail, password: password);
      final bAuth =
          await b.auth.signInWithPassword(email: bEmail, password: password);
      final bId = bAuth.user!.id;

      final tokens =
          await b.from('device_tokens').select().eq('user_id', bId) as List;
      // ignore: avoid_print
      print('PROBE B device_tokens rows=${tokens.length}');
      for (final t in tokens) {
        final m = t as Map<String, dynamic>;
        // ignore: avoid_print
        print('PROBE   platform=${m['platform']} token=${_mask('${m['token']}')} '
            'updated_at=${m['updated_at']}');
      }

      final prefs = await b
          .from('notification_preferences')
          .select()
          .eq('user_id', bId) as List;
      // ignore: avoid_print
      print('PROBE B notification_preferences=${prefs.isEmpty ? 'none (defaults)' : prefs.first}');

      final messages = await b
          .from('messages')
          .select('content, created_at')
          .order('created_at', ascending: false) as List;
      // ignore: avoid_print
      print('PROBE B-visible messages=${messages.length}');
      for (final m in messages.take(6)) {
        final row = m as Map<String, dynamic>;
        // ignore: avoid_print
        print('PROBE   msg "${row['content']}" at ${row['created_at']}');
      }

      final inter = await b
          .from('interactions')
          .select('sender_id, interaction_type, created_at, viewed_at')
          .order('created_at', ascending: false) as List;
      // ignore: avoid_print
      print('PROBE B-visible interactions=${inter.length}');
      for (final i in inter.take(5)) {
        final row = i as Map<String, dynamic>;
        // ignore: avoid_print
        print('PROBE   ${row['interaction_type']} '
            'from=${row['sender_id'] == bId ? 'B(me)' : 'A'} '
            'at ${row['created_at']} viewed=${row['viewed_at'] != null}');
      }

      if (dispatch.isNotEmpty) {
        final res = await a.functions.invoke(
          'push-dispatch',
          body: {'event_type': dispatch},
        );
        // ignore: avoid_print
        print('PROBE push-dispatch($dispatch) status=${res.status} data=${res.data}');
      }
    } finally {
      await a.dispose();
      await b.dispose();
    }
  }, skip: skip, timeout: const Timeout(Duration(seconds: 90)));
}
