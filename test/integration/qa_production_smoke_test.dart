import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/qa_fixtures.dart';

/// Opt-in minimal production smoke test.
/// Runs ONLY when explicitly enabled:
///   flutter test test/integration/qa_production_smoke_test.dart \
///     --dart-define-from-file=.env --dart-define=RUN_PROD_SMOKE=true
///
/// Guarantees teardown via [QaCleanupRegistry] (calls `delete_my_account` on
/// every created temp account even if an assertion fails mid-test).
void main() {
  const url = String.fromEnvironment('SUPABASE_URL');
  const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  const runSmoke = bool.fromEnvironment('RUN_PROD_SMOKE');

  test(
    'Production smoke: 2 QA accounts + intruder RLS denial + diagnostics + guaranteed cleanup',
    () async {
      final cleanup = QaCleanupRegistry();
      final rand = Random.secure();
      final tag = '${DateTime.now().millisecondsSinceEpoch}.${rand.nextInt(9999)}';
      final password = 'Qa!${rand.nextInt(999999)}Zz${rand.nextInt(999)}';

      Future<SupabaseClient> newClient() async => SupabaseClient(url, anonKey);

      final a = await newClient();
      final b = await newClient();
      final intruder = await newClient();

      Future<String> createTempAccount(SupabaseClient c, String label) async {
        final email = 'qa.smoke.$label.$tag@example.com';
        final res = await c.auth.signUp(email: email, password: password);
        final uid = res.user!.id;
        cleanup.register('delete_user_account($label)', () async {
          try {
            await c.rpc('delete_user_account', params: {'user_id': uid});
          } finally {
            await c.auth.signOut();
            await c.dispose();
          }
        });
        return uid;
      }

      try {
        final uidA = await createTempAccount(a, 'a');
        final uidB = await createTempAccount(b, 'b');
        await createTempAccount(intruder, 'intruder');

        await a.from('profiles').upsert({
          'id': uidA,
          'display_name': 'QA Smoke Boy',
          'avatar_type': 'boy',
        });
        await b.from('profiles').upsert({
          'id': uidB,
          'display_name': 'QA Smoke Girl',
          'avatar_type': 'girl',
        });

        final coupleId = await a.rpc('create_couple', params: {
          'welcome_message': 'QA smoke check',
        }) as String;
        final coupleRow = await a
            .from('couples')
            .select('invite_code')
            .eq('id', coupleId)
            .single();
        final code = coupleRow['invite_code'] as String;

        await b.rpc('redeem_invite_code', params: {'code': code});

        // Intruder must not see the couple row under RLS.
        final intruderView = await intruder
            .from('couples')
            .select('id')
            .eq('id', coupleId);
        expect(intruderView, isEmpty);

        // Diagnostics RPC accepts <= 10-char theme code (ADR-ENV-27).
        await a.rpc('report_client_error', params: {
          'p_severity': 'warn',
          'p_source': 'qa_smoke',
          'p_operation': 'smoke.verify',
          'p_error_type': 'SmokeCheck',
          'p_message': 'Automated smoke ping',
          'p_theme': 'royal',
        });
      } finally {
        await cleanup.runAll();
      }
    },
    skip: (!runSmoke || url.isEmpty || anonKey.isEmpty)
        ? 'Opt-in production smoke test: pass --dart-define-from-file=.env --dart-define=RUN_PROD_SMOKE=true'
        : false,
  );
}
