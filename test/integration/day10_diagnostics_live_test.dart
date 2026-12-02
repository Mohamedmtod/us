import 'dart:io';

import 'package:between_us/core/diagnostics/app_diagnostics.dart';
import 'package:between_us/env_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Live RLS/RPC proof for ADR-ENV-14 (`app_error_logs` + `report_client_error`).
///
/// Requires the migration `20261202000100_adr_env_14_app_error_logs.sql` to be
/// applied to the project. Run with:
///   flutter test test/integration/day10_diagnostics_live_test.dart \
///     --dart-define-from-file=.env
/// Uses two TEMPORARY accounts and deletes them at the end.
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

Map<String, dynamic> _params({
  String severity = 'error',
  String source = 'ui',
  String operation = 'qa.live_probe',
  String message = 'QA recoverable error',
  Map<String, Object?>? context,
}) =>
    {
      'p_severity': severity,
      'p_source': source,
      'p_operation': operation,
      'p_route': '/home',
      'p_error_type': 'QaException',
      'p_error_code': 'qa',
      'p_message': message,
      'p_stack_trace': '#0 main (package:between_us/main.dart:1:1)',
      'p_platform': 'android',
      'p_app_version': AppInfo.version,
      'p_locale': 'ar',
      'p_theme': 'dark',
      'p_context': context ?? {'feature': 'qa', 'attempt': 1},
    };

void main() {
  final skip = EnvConfig.isConfigured
      ? null
      : 'Requires --dart-define-from-file=.env for live Supabase verification';

  setUpAll(() => HttpOverrides.global = null);

  test(
    'signed-in client can report but cannot read, change or impersonate',
    () async {
      final ts = DateTime.now().millisecondsSinceEpoch;
      const password = 'BetweenUs_QA_2026!';
      final a = _client();
      final b = _client();
      final anon = _client();
      try {
        final authA = await a.auth
            .signUp(email: 'qa.diag.a.$ts@gmail.com', password: password);
        final authB = await b.auth
            .signUp(email: 'qa.diag.b.$ts@gmail.com', password: password);
        expect(authA.session, isNotNull);
        expect(authB.session, isNotNull);

        // 1. A signed-in client CAN report (returns the new row id).
        final id = await a.rpc('report_client_error', params: _params());
        expect(id, isA<String>());

        // 2. ...but cannot read the table back (no SELECT privilege/policy).
        await expectLater(
          () => a.from('app_error_logs').select().limit(1),
          throwsA(isA<PostgrestException>()),
        );
        // 3. ...nor update or delete.
        await expectLater(
          () => a
              .from('app_error_logs')
              .update({'message': 'tampered'}).eq('id', id as String),
          throwsA(isA<PostgrestException>()),
        );
        await expectLater(
          () => a.from('app_error_logs').delete().eq('id', id as String),
          throwsA(isA<PostgrestException>()),
        );
        // 4. ...nor insert directly (the RPC is the only write path).
        await expectLater(
          () => a.from('app_error_logs').insert({
            'severity': 'error',
            'source': 'ui',
            'operation': 'direct',
            'error_type': 'X',
            'message': 'direct insert',
          }),
          throwsA(isA<PostgrestException>()),
        );

        // 5. Another user cannot read A's logs either.
        await expectLater(
          () => b.from('app_error_logs').select().limit(1),
          throwsA(isA<PostgrestException>()),
        );

        // 6. No impersonation: the RPC has no user parameter, and a payload
        //    that tries to smuggle one is rejected as an unknown function.
        await expectLater(
          () => a.rpc('report_client_error', params: {
            ..._params(),
            'p_user_id': authB.user!.id,
          }),
          throwsA(isA<PostgrestException>()),
        );

        // 7. Validation: unknown severity/source and oversized fields.
        await expectLater(
          () => a.rpc('report_client_error', params: _params(severity: 'boom')),
          throwsA(isA<PostgrestException>()),
        );
        await expectLater(
          () => a.rpc('report_client_error', params: _params(source: 'evil')),
          throwsA(isA<PostgrestException>()),
        );
        await expectLater(
          () => a.rpc('report_client_error',
              params: _params(message: 'x' * 501)),
          throwsA(isA<PostgrestException>()),
        );
        await expectLater(
          () => a.rpc('report_client_error',
              params: _params(operation: 'o' * 81)),
          throwsA(isA<PostgrestException>()),
        );

        // 8. Non-allowlisted / non-scalar context keys are accepted but
        //    silently dropped (the call must not fail).
        final ok = await a.rpc('report_client_error',
            params: _params(context: {
              'note': 'private text',
              'email': 'a@b.com',
              'feature': 'qa',
              'nested': {'x': 1},
            }));
        expect(ok, isA<String>());

        // 9. Anonymous (no session) callers cannot report.
        await expectLater(
          () => anon.rpc('report_client_error', params: _params()),
          throwsA(isA<PostgrestException>()),
        );
      } finally {
        for (final c in [a, b]) {
          final u = c.auth.currentUser;
          if (u != null) {
            try {
              await c.rpc('delete_user_account', params: {'user_id': u.id});
            } catch (_) {}
          }
          await c.dispose();
        }
        await anon.dispose();
      }
    },
    timeout: const Timeout(Duration(seconds: 120)),
    skip: skip,
  );

  test(
    'per-user rate limit: writes beyond 60/hour are silently ignored',
    () async {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final a = _client();
      try {
        final auth = await a.auth.signUp(
          email: 'qa.diag.rate.$ts@gmail.com',
          password: 'BetweenUs_QA_2026!',
        );
        expect(auth.session, isNotNull);
        var stored = 0;
        Object? last;
        for (var i = 0; i < 63; i++) {
          last = await a.rpc('report_client_error',
              params: _params(operation: 'qa.rate.$i'));
          if (last != null) stored++;
        }
        expect(stored, 60, reason: 'first 60 stored, remainder ignored');
        expect(last, isNull, reason: 'over-limit calls return NULL, not an error');
      } finally {
        final u = a.auth.currentUser;
        if (u != null) {
          try {
            await a.rpc('delete_user_account', params: {'user_id': u.id});
          } catch (_) {}
        }
        await a.dispose();
      }
    },
    timeout: const Timeout(Duration(seconds: 180)),
    skip: skip,
  );
}
