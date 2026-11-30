import 'package:between_us/app.dart';
import 'package:between_us/env_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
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
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  var supabaseInitialized = false;

  Future<void> ensureSupabase() async {
    EnvConfig.assertConfigured();
    if (!supabaseInitialized) {
      await Supabase.initialize(
        url: EnvConfig.supabaseUrl,
        publishableKey: EnvConfig.supabaseAnonKey,
      );
      supabaseInitialized = true;
    }
  }

  testWidgets('Device UI boot and live anon RLS/RPC checks on Android', (
    tester,
  ) async {
    await ensureSupabase();

    await tester.pumpWidget(const ProviderScope(child: BetweenUsApp()));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Confirm LoginScreen renders in Arabic RTL by default
    expect(find.text('أهلاً بيك تاني'), findsOneWidget);

    // Toggle language to English LTR and verify
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);

    // Navigate to SignupScreen and back
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Create Your Space'), findsOneWidget);

    final anonClient = _createTestClient();
    try {
      for (final table in ['profiles', 'couples', 'user_statuses']) {
        final rows = await anonClient.from(table).select().limit(1);
        expect(rows, isEmpty);
      }
      await expectLater(
        () => anonClient.rpc(
          'create_couple',
          params: {
            'member_one_id': '00000000-0000-0000-0000-000000000000',
            'welcome_message': null,
          },
        ),
        throwsA(isA<PostgrestException>()),
      );
    } finally {
      await anonClient.dispose();
    }
  });

  testWidgets('Live two-account signup, profile, pairing, RLS rejection, and cleanup', (
    tester,
  ) async {
    await ensureSupabase();

    final ts = DateTime.now().millisecondsSinceEpoch;
    final clientA = _createTestClient();
    final clientB = _createTestClient();
    final clientC = _createTestClient();

    const password = 'BetweenUs_QA_2026!';
    final emailA = 'qa.day1.a.$ts@gmail.com';
    final emailB = 'qa.day1.b.$ts@gmail.com';
    final emailC = 'qa.day1.c.$ts@gmail.com';

    try {
      final authA = await clientA.auth.signUp(email: emailA, password: password);
      expect(
        authA.session,
        isNotNull,
        reason:
            'Supabase Auth returned null session (Confirm email is enabled on project Auth settings)',
      );
      final userA = authA.user!;

      final authB = await clientB.auth.signUp(email: emailB, password: password);
      expect(authB.session, isNotNull);
      final userB = authB.user!;

      final authC = await clientC.auth.signUp(email: emailC, password: password);
      expect(authC.session, isNotNull);
      final userC = authC.user!;

      // Create profiles (with and without optional birth_date)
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

      // A creates couple & gets invite code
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

      // B redeems invite code
      final redeemedCoupleId = await clientB.rpc(
        'redeem_invite_code',
        params: {
          'invite_code': inviteCode!,
          'member_two_id': userB.id,
        },
      ) as String;
      expect(redeemedCoupleId, coupleId);

      // C attempts third-member join -> must fail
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

      // C attempts unauthorized RLS read of A's couple & profile -> must return empty
      final cReadCouples =
          await clientC.from('couples').select().eq('id', coupleId);
      expect(cReadCouples, isEmpty);

      final cReadProfileA =
          await clientC.from('profiles').select().eq('id', userA.id);
      expect(cReadProfileA, isEmpty);

      // Cleanup: unpair
      await clientA.rpc('unpair_couple', params: {'couple_id': coupleId});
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
  });
}
