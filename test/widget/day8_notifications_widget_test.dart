import 'dart:async';

import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/constants/quick_presets.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/datasources/local_storage.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/data/models/notification_preferences_model.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/data/repositories/couple_repository.dart';
import 'package:between_us/data/repositories/interactions_repository.dart';
import 'package:between_us/data/repositories/messages_repository.dart';
import 'package:between_us/data/repositories/notifications_repository.dart';
import 'package:between_us/data/repositories/profile_repository.dart';
import 'package:between_us/data/repositories/status_repository.dart';
import 'package:between_us/features/home/presentation/home_screen.dart';
import 'package:between_us/features/notifications/presentation/notifications_screen.dart';
import 'package:between_us/features/profile/presentation/settings_screen.dart';
import 'package:between_us/features/widget_sync/data/home_widget_service.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/character_scene_provider.dart';
import 'package:between_us/providers/couple_provider.dart';
import 'package:between_us/providers/interactions_provider.dart';
import 'package:between_us/providers/messages_provider.dart';
import 'package:between_us/providers/notifications_provider.dart';
import 'package:between_us/providers/partner_status_provider.dart';
import 'package:between_us/providers/user_status_provider.dart';
import 'package:between_us/providers/widget_payload_provider.dart';
import 'package:between_us/shared/widgets/in_app_banner_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _TrackingNotificationsRepo implements NotificationsRepository {
  NotificationPreferences stored = NotificationPreferences.defaultsFor('u1');

  @override
  Future<void> dispatchPush(
    String eventType, {
    String? subtype,
    String? interactionId,
    String? interactionType,
    String? variant,
    String? status,
  }) async {}

  @override
  Future<NotificationPreferences> fetchPreferences(String userId) async =>
      stored;

  @override
  Future<void> upsertDeviceToken({
    required String userId,
    required String platform,
    required String token,
  }) async {}

  @override
  Future<NotificationPreferences> upsertPreferences(
    NotificationPreferences prefs,
  ) async {
    stored = prefs;
    return prefs;
  }
}

class _TrackingProfileRepo implements ProfileRepository {
  UserProfile? saved;

  @override
  Future<UserProfile?> fetchProfile(String userId) async => saved;

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    saved = profile;
    return profile;
  }
}

class _StubStatusRepo implements StatusRepository {
  static const _status = UserStatus(userId: 'u1', coupleId: 'c1');

  @override
  Future<UserStatus?> fetchMyStatus(String userId) async => _status;

  @override
  Future<UserStatus?> fetchPartnerStatus() async => null;

  @override
  Future<UserStatus> updateActivity({
    required ActivityId activity,
    DateTime? expiresAt,
  }) async =>
      _status;

  @override
  Future<UserStatus> updateMood(MoodId mood) async => _status;

  @override
  Future<UserStatus> updateAvailability(AvailabilityId availability) async =>
      _status;

  @override
  Future<UserStatus> applyPreset(QuickPresetId preset) async => _status;

  @override
  Future<UserStatus> syncFullStatus(UserStatus status) async => status;

  @override
  RealtimeChannel subscribeToPartnerChanges({
    required String coupleId,
    String? partnerUserId,
    required void Function() onStatusChanged,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> unsubscribeChannel(RealtimeChannel channel) async {}
}

class _StubMessagesRepo implements MessagesRepository {
  @override
  Future<List<LittleNote>> fetchRecentNotes(String coupleId,
          {int limit = 25}) async =>
      const [];

  @override
  Future<LittleNote> sendNote(
          {required String coupleId, required String content}) =>
      throw UnimplementedError();

  @override
  RealtimeChannel subscribeToNotes(
          {required String coupleId, required void Function() onChanged}) =>
      throw UnimplementedError();

  @override
  Future<void> unsubscribeChannel(RealtimeChannel channel) async {}
}

class _StubInteractionsRepo implements InteractionsRepository {
  @override
  Future<List<CoupleInteraction>> fetchRecentInteractions(String coupleId,
          {int limit = 25}) async =>
      const [];

  @override
  Future<void> markViewed(String interactionId) async {}

  @override
  Future<void> respondToInteraction({
    required String interactionId,
    required dynamic status,
  }) async {}

  @override
  Future<CoupleInteraction> sendInteraction({
    required String coupleId,
    required String receiverId,
    required dynamic type,
    dynamic variant,
  }) =>
      throw UnimplementedError();

  @override
  RealtimeChannel subscribeToInteractions(
          {required String coupleId, required void Function() onChanged}) =>
      throw UnimplementedError();

  @override
  Future<void> unsubscribeChannel(RealtimeChannel channel) async {}
}

class _StubCoupleRepo implements CoupleRepository {
  @override
  Future<Couple> createCouple({String? welcomeMessage}) =>
      throw UnimplementedError();

  @override
  Future<Couple?> fetchCurrentCouple() async => null;

  @override
  Future<String> generateInviteCode(String coupleId) =>
      throw UnimplementedError();

  @override
  Future<DateTime> markWelcomeSeen(String coupleId) =>
      throw UnimplementedError();

  @override
  Future<Couple> redeemInviteCode(String inviteCode) =>
      throw UnimplementedError();

  @override
  Future<void> unpairCouple(String coupleId) async {}
}

class _NoOpWidgetService extends HomeWidgetService {
  _NoOpWidgetService() : super(adapter: _NoOpAdapter());
}

class _NoOpAdapter implements HomeWidgetAdapter {
  @override
  Future<void> setAppGroupId(String groupId) async {}

  @override
  Future<void> saveWidgetData(String id, String data) async {}

  @override
  Future<void> updateWidgets() async {}

  @override
  Stream<Uri?> get widgetClicked => const Stream.empty();

  @override
  Future<Uri?> initiallyLaunchedFromApp() async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'NotificationsScreen saves selective preferences independently of Availability',
      (tester) async {
    final repo = _TrackingNotificationsRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          notificationsRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const NotificationsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Little Notes'), findsOneWidget);
    expect(find.text('Interactions & Gestures'), findsOneWidget);
    expect(find.text('Status Changes'), findsOneWidget);

    await tester.tap(find.widgetWithText(SwitchListTile, 'Status Changes'));
    await tester.pumpAndSettle();
    expect(repo.stored.statusNotificationsEnabled, isTrue);
  });

  testWidgets('SettingsScreen persists hide_activity privacy toggle',
      (tester) async {
    final profileRepo = _TrackingProfileRepo()
      ..saved = const UserProfile(
        id: 'u1',
        displayName: 'Mohamed',
        avatarType: AvatarType.boy,
        hideActivity: false,
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(profileRepo),
          currentProfileProvider
              .overrideWith((ref) => profileRepo.fetchProfile('u1')),
          currentCoupleProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const SettingsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    final toggle =
        find.widgetWithText(SwitchListTile, 'Hide Activity Temporarily');
    expect(toggle, findsOneWidget);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(profileRepo.saved?.hideActivity, isTrue);
  });

  testWidgets(
      'HomeScreen displays gentle In-App banner on Realtime note when notesEnabled is true',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final notesStream = StreamController<List<LittleNote>>();
    addTearDown(notesStream.close);

    final notifRepo = _TrackingNotificationsRepo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          currentCoupleProvider.overrideWith(
            (ref) async => const Couple(
              id: 'c1',
              memberOne: 'u1',
              memberTwo: 'u2',
            ),
          ),
          currentProfileProvider.overrideWith(
            (ref) async => const UserProfile(
              id: 'u1',
              displayName: 'Mohamed',
              avatarType: AvatarType.boy,
            ),
          ),
          partnerProfileProvider.overrideWith(
            (ref) async => const UserProfile(
              id: 'u2',
              displayName: 'Tasbeeh',
              avatarType: AvatarType.girl,
            ),
          ),
          statusRepositoryProvider.overrideWithValue(_StubStatusRepo()),
          userStatusProvider.overrideWith(
            (ref) => UserStatusNotifier(
              repo: _StubStatusRepo(),
              storage: LocalStatusStorage(),
              userId: 'u1',
              coupleId: 'c1',
            ),
          ),
          partnerStatusProvider.overrideWith((ref) => const Stream.empty()),
          interactionsRepositoryProvider
              .overrideWithValue(_StubInteractionsRepo()),
          interactionsProvider.overrideWith((ref) => const Stream.empty()),
          messagesRepositoryProvider.overrideWithValue(_StubMessagesRepo()),
          messagesProvider.overrideWith((ref) => notesStream.stream),
          coupleRepositoryProvider.overrideWithValue(_StubCoupleRepo()),
          homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
          notificationsRepositoryProvider.overrideWithValue(notifRepo),
          characterManifestKeysProvider
              .overrideWith((ref) async => {'boy_base', 'girl_base'}),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const HomeScreen(),
        ),
      ),
    );

    // Baseline empty snapshot -> no banner
    notesStream.add(const []);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(InAppBannerOverlay), findsNothing);

    // Realtime partner note arrives -> gentle banner shown
    notesStream.add([
      LittleNote(
        id: 'n_live_1',
        coupleId: 'c1',
        senderId: 'u2',
        content: 'Private lock-screen secret',
        createdAt: DateTime.now().toUtc(),
      ),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(InAppBannerOverlay), findsOneWidget);
    expect(find.text('Tasbeeh سابتلك كلمة حلوة 💌'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
  });
}
