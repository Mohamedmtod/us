import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/data/repositories/auth_repository.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/couple_provider.dart';
import 'package:between_us/providers/interactions_provider.dart';
import 'package:between_us/providers/messages_provider.dart';
import 'package:between_us/providers/partner_status_provider.dart';
import 'package:between_us/shared/lifecycle/resume_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _AuthRepo implements AuthRepository {
  _AuthRepo({required this.signedIn});

  final bool signedIn;

  @override
  User? get currentUser => signedIn
      ? const User(
          id: 'u1',
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: '2026-12-01T00:00:00Z',
        )
      : null;

  @override
  Stream<AuthState> get onAuthStateChange => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Counts {
  int messages = 0;
  int interactions = 0;
  int partnerStatus = 0;
  int partnerProfile = 0;
}

Widget _app(_Counts counts, {required bool signedIn}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(_AuthRepo(signedIn: signedIn)),
      messagesProvider.overrideWith((ref) {
        counts.messages++;
        return Stream<List<LittleNote>>.value(const []);
      }),
      interactionsProvider.overrideWith((ref) {
        counts.interactions++;
        return Stream<List<CoupleInteraction>>.value(const []);
      }),
      partnerStatusProvider.overrideWith((ref) {
        counts.partnerStatus++;
        return Stream<UserStatus?>.value(null);
      }),
      partnerProfileProvider.overrideWith((ref) async {
        counts.partnerProfile++;
        return null as UserProfile?;
      }),
    ],
    child: MaterialApp(
      home: ResumeRefresh(
        child: Consumer(
          builder: (context, ref, _) {
            // Keep every provider alive, as the Home screen does.
            ref.watch(messagesProvider);
            ref.watch(interactionsProvider);
            ref.watch(partnerStatusProvider);
            ref.watch(partnerProfileProvider);
            return const Scaffold(body: Text('HOME'));
          },
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'returning from background re-fetches notes, gestures, partner status '
    'and partner profile',
    (tester) async {
      final counts = _Counts();
      await tester.pumpWidget(_app(counts, signedIn: true));
      await tester.pump();
      expect(
        [
          counts.messages,
          counts.interactions,
          counts.partnerStatus,
          counts.partnerProfile,
        ],
        [1, 1, 1, 1],
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      // Nothing is re-fetched just by going to the background.
      expect(counts.messages, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();

      expect(counts.messages, 2, reason: 'little notes re-fetched on resume');
      expect(counts.interactions, 2, reason: 'gestures re-fetched on resume');
      expect(counts.partnerStatus, 2, reason: 'partner status re-fetched');
      expect(counts.partnerProfile, 2, reason: 'partner profile re-fetched');
    },
  );

  testWidgets('signed-out users are not refreshed on resume', (tester) async {
    final counts = _Counts();
    await tester.pumpWidget(_app(counts, signedIn: false));
    await tester.pump();
    final before = counts.messages;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();

    expect(counts.messages, before);
  });
}
