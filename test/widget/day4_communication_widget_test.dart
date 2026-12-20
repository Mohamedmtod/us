import 'package:between_us/core/theme/app_icons.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/data/repositories/couple_repository.dart';
import 'package:between_us/data/repositories/interactions_repository.dart';
import 'package:between_us/data/repositories/messages_repository.dart';
import 'package:between_us/features/interactions/presentation/interactions_section.dart';
import 'package:between_us/features/messages/presentation/little_notes_section.dart';
import 'package:between_us/features/pairing/presentation/welcome_envelope_screen.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/couple_provider.dart';
import 'package:between_us/providers/interactions_provider.dart';
import 'package:between_us/providers/messages_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeCoupleRepo implements CoupleRepository {
  int markSeenCalls = 0;

  @override
  Future<DateTime> markWelcomeSeen(String coupleId) async {
    markSeenCalls++;
    return DateTime.utc(2026, 11, 30);
  }

  @override
  Future<Couple> createCouple({String? welcomeMessage}) =>
      throw UnimplementedError();

  @override
  Future<Couple?> fetchCurrentCouple() async => null;

  @override
  Future<String> generateInviteCode(String coupleId) =>
      throw UnimplementedError();

  @override
  Future<Couple> redeemInviteCode(String inviteCode) =>
      throw UnimplementedError();

  @override
  Future<void> unpairCouple(String coupleId) async {}
}

class _FakeMessagesRepo implements MessagesRepository {
  final List<String> sentNotes = [];

  @override
  Future<List<LittleNote>> fetchRecentNotes(String coupleId, {int limit = 25}) async =>
      const [];

  @override
  Future<LittleNote> sendNote({
    required String coupleId,
    required String content,
  }) async {
    sentNotes.add(content);
    return LittleNote(
      id: 'm1',
      coupleId: coupleId,
      senderId: 'u1',
      content: content,
      createdAt: DateTime.now().toUtc(),
    );
  }

  @override
  RealtimeChannel subscribeToNotes({
    required String coupleId,
    required void Function() onChanged,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> unsubscribeChannel(RealtimeChannel channel) async {}
}

class _FakeInteractionsRepo implements InteractionsRepository {
  final List<InteractionType> sentTypes = [];

  @override
  Future<List<CoupleInteraction>> fetchRecentInteractions(
    String coupleId, {
    int limit = 25,
  }) async =>
      const [];

  @override
  Future<void> markViewed(String interactionId) async {}

  @override
  Future<void> respondToInteraction({
    required String interactionId,
    required InteractionRequestStatus status,
  }) async {}

  @override
  Future<CoupleInteraction> sendInteraction({
    required String coupleId,
    required String receiverId,
    required InteractionType type,
    KissVariant? variant,
  }) async {
    sentTypes.add(type);
    return CoupleInteraction(
      id: 'i1',
      coupleId: coupleId,
      senderId: 'u1',
      receiverId: receiverId,
      interactionType: type,
      variant: variant,
      createdAt: DateTime.now().toUtc(),
    );
  }

  @override
  RealtimeChannel subscribeToInteractions({
    required String coupleId,
    required void Function() onChanged,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> unsubscribeChannel(RealtimeChannel channel) async {}
}

void main() {
  testWidgets('WelcomeEnvelopeScreen shows default fallback & skips mark on replay', (
    tester,
  ) async {
    final fakeCoupleRepo = _FakeCoupleRepo();
    const couple = Couple(
      id: 'c1',
      memberOne: 'u1',
      memberTwo: 'u2',
      welcomeMessage: null,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          coupleRepositoryProvider.overrideWithValue(fakeCoupleRepo),
          currentCoupleProvider.overrideWith((ref) async => couple),
          currentProfileProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const WelcomeEnvelopeScreen(isReplay: true),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('اضغط لفتح الظرف'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(
      find.text('عملتلك المكان ده عشان نفضل قريبين حتى لو مشغولين 🤍'),
      findsOneWidget,
    );
    expect(fakeCoupleRepo.markSeenCalls, 0);
  });

  testWidgets('LittleNotesSection quick-picks & InteractionsSection reply back work', (
    tester,
  ) async {
    final fakeMsgRepo = _FakeMessagesRepo();
    final fakeIntRepo = _FakeInteractionsRepo();
    const couple = Couple(id: 'c1', memberOne: 'u1', memberTwo: 'u2');
    const me = UserProfile(id: 'u1', displayName: 'Mohamed', avatarType: AvatarType.boy);
    const partner = UserProfile(id: 'u2', displayName: 'Tasbeeh', avatarType: AvatarType.girl);

    final incoming = CoupleInteraction(
      id: 'in1',
      coupleId: 'c1',
      senderId: 'u2',
      receiverId: 'u1',
      interactionType: InteractionType.hug,
      createdAt: DateTime.now().toUtc(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          currentCoupleProvider.overrideWith((ref) async => couple),
          currentProfileProvider.overrideWith((ref) async => me),
          partnerProfileProvider.overrideWith((ref) async => partner),
          messagesRepositoryProvider.overrideWithValue(fakeMsgRepo),
          interactionsRepositoryProvider.overrideWithValue(fakeIntRepo),
          messagesProvider.overrideWith((ref) => Stream.value(const [])),
          interactionsProvider.overrideWith((ref) => Stream.value([incoming])),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: ListView(
              children: [
                InteractionsSection(now: DateTime.now().toUtc()),
                LittleNotesSection(now: DateTime.now().toUtc()),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.pump();
    await tester.pumpAndSettle();

    // Tap 1-Tap Action CTA (boy responding to incoming hug -> احضنها 🤍)
    await tester.ensureVisible(find.text('احضنها 🤍'));
    await tester.tap(find.text('احضنها 🤍'));
    await tester.pumpAndSettle();
    expect(fakeIntRepo.sentTypes, contains(InteractionType.hug));

    // Quick-pick note & send
    await tester.ensureVisible(find.text('وحشتيني 🤍'));
    await tester.tap(find.text('وحشتيني 🤍'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(AppIcons.send));
    await tester.tap(find.byIcon(AppIcons.send));
    await tester.pumpAndSettle();
    expect(fakeMsgRepo.sentNotes, ['وحشتيني 🤍']);
  });
}
