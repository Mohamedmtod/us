import 'package:between_us/app.dart';
import 'package:between_us/env_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Day 1 live Supabase connection, pairing, RLS, and UI boot', (
    tester,
  ) async {
    EnvConfig.assertConfigured();

    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabaseAnonKey,
    );

    await tester.pumpWidget(const ProviderScope(child: BetweenUsApp()));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Confirm login screen renders on Android Emulator
    expect(find.text('أهلاً بيك تاني'), findsOneWidget);

    final ts = DateTime.now().millisecondsSinceEpoch;
    final clientA = SupabaseClient(
      EnvConfig.supabaseUrl,
      EnvConfig.supabaseAnonKey,
    );
    final clientB = SupabaseClient(
      EnvConfig.supabaseUrl,
      EnvConfig.supabaseAnonKey,
    );
    final clientC = SupabaseClient(
      EnvConfig.supabaseUrl,
      EnvConfig.supabaseAnonKey,
    );

    const password = 'BetweenUs_QA_2026!';
    final emailA = 'qa.day1.a.$ts@betweenus-test.dev';
    final emailB = 'qa.day1.b.$ts@betweenus-test.dev';
    final emailC = 'qa.day1.c.$ts@betweenus-test.dev';

    try {
      final authA = await clientA.auth.signUp(email: emailA, password: password);
      expect(
        authA.session,
        isNotNull,
        reason:
            'Supabase Auth returned null session (email confirmation may be enabled)',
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

      // Cleanup: unpair & delete all 3 test accounts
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
