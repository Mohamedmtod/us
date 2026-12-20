import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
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
import 'package:between_us/shared/animations/breathing_character.dart';
import 'package:between_us/shared/animations/interaction_takeover_overlay.dart';
import 'package:between_us/shared/animations/motion_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _TrackingInteractionsRepo implements InteractionsRepository {
  final List<String> markedViewedIds = [];

  @override
  Future<void> markViewed(String interactionId) async {
    markedViewedIds.add(interactionId);
  }

  @override
  Future<List<CoupleInteraction>> fetchRecentInteractions(
    String coupleId, {
    int limit = 25,
  }) async =>
      const [];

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
  }) =>
      throw UnimplementedError();

  @override
  RealtimeChannel subscribeToInteractions({
    required String coupleId,
    required void Function() onChanged,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> unsubscribeChannel(RealtimeChannel channel) async {}
}

class _TrackingProfileRepo implements ProfileRepository {
  UserProfile? savedProfile;

  @override
  Future<UserProfile?> fetchProfile(String userId) async => savedProfile;

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    savedProfile = profile;
    return profile;
  }
}

class _StubStatusRepo implements StatusRepository {
  static const _status = UserStatus(userId: 'u2', coupleId: 'c1');

  @override
  Future<UserStatus?> fetchMyStatus(String userId) async => _status;

  @override
  Future<UserStatus?> fetchPartnerStatus() async => null;

  @override
  Future<UserStatus> updateActivity({
    required ActivityId activity,
    DateTime? expiresAt,
  }) async =>
      _status.copyWith(activityId: activity);

  @override
  Future<UserStatus> updateMood(MoodId mood) async =>
      _status.copyWith(moodId: mood);

  @override
  Future<UserStatus> updateAvailability(AvailabilityId availability) async =>
      _status.copyWith(availabilityId: availability);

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
  Future<List<LittleNote>> fetchRecentNotes(
    String coupleId, {
    int limit = 25,
  }) async =>
      const [];

  @override
  Future<LittleNote> sendNote({
    required String coupleId,
    required String content,
  }) =>
      throw UnimplementedError();

  @override
  RealtimeChannel subscribeToNotes({
    required String coupleId,
    required void Function() onChanged,
  }) =>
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

class _StubNotificationsRepo implements NotificationsRepository {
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
      NotificationPreferences.defaultsFor(userId);

  @override
  Future<void> upsertDeviceToken({
    required String userId,
    required String platform,
    required String token,
  }) async {}

  @override
  Future<NotificationPreferences> upsertPreferences(
    NotificationPreferences prefs,
  ) async =>
      prefs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'BreathingCharacter wraps RepaintBoundary and respects disableAnimations + lifecycle pause',
      (tester) async {
    Widget buildFrame({required bool disableAnimations, required bool animate}) {
      return MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) {
              final effective = MotionPolicy.shouldAnimate(
                context,
                appResumed: animate,
              );
              return BreathingCharacter(
                animate: effective,
                child: const SizedBox(width: 64, height: 64),
              );
            },
          ),
        ),
      );
    }

    await tester.pumpWidget(
      buildFrame(disableAnimations: false, animate: true),
    );
    expect(find.byKey(const ValueKey('breathing_repaint_boundary')),
        findsOneWidget);
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    await tester.pumpWidget(
      buildFrame(disableAnimations: true, animate: true),
    );
    expect(tester.binding.transientCallbackCount, 0);

    await tester.pumpWidget(
      buildFrame(disableAnimations: false, animate: false),
    );
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets(
      'HomeScreen shows 2s takeover for unviewed hug, calls markViewed once, and respects reduce_motion',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final interactionsRepo = _TrackingInteractionsRepo();
    final incomingHug = CoupleInteraction(
      id: 'hug-1',
      coupleId: 'c1',
      senderId: 'u1',
      receiverId: 'u2',
      interactionType: InteractionType.hug,
      status: InteractionRequestStatus.accepted,
      createdAt: DateTime.now().toUtc(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('u2'),
          currentCoupleProvider.overrideWith(
            (ref) async => Couple(
              id: 'c1',
              memberOne: 'u1',
              memberTwo: 'u2',
              createdAt: DateTime.utc(2026, 12, 1),
            ),
          ),
          currentProfileProvider.overrideWith(
            (ref) async => const UserProfile(
              id: 'u2',
              displayName: 'تسنيم',
              avatarType: AvatarType.girl,
              reduceMotion: true,
            ),
          ),
          partnerProfileProvider.overrideWith(
            (ref) async => const UserProfile(
              id: 'u1',
              displayName: 'محمد',
              avatarType: AvatarType.boy,
            ),
          ),
          statusRepositoryProvider.overrideWithValue(_StubStatusRepo()),
          userStatusProvider.overrideWith(
            (ref) => UserStatusNotifier(
              repo: _StubStatusRepo(),
              storage: LocalStatusStorage(),
              userId: 'u2',
              coupleId: 'c1',
            ),
          ),
          partnerStatusProvider.overrideWith((ref) => const Stream.empty()),
          interactionsRepositoryProvider.overrideWithValue(interactionsRepo),
          interactionsProvider
              .overrideWith((ref) => Stream.value([incomingHug])),
          messagesRepositoryProvider.overrideWithValue(_StubMessagesRepo()),
          messagesProvider.overrideWith((ref) => const Stream.empty()),
          coupleRepositoryProvider.overrideWithValue(_StubCoupleRepo()),
          homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
          notificationsRepositoryProvider
              .overrideWithValue(_StubNotificationsRepo()),
          characterManifestKeysProvider
              .overrideWith((ref) async => {'boy_base'}),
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

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(InteractionTakeoverOverlay), findsOneWidget);
    expect(interactionsRepo.markedViewedIds, ['hug-1']);

    await tester.pump(const Duration(seconds: 2, milliseconds: 100));
    expect(find.byType(InteractionTakeoverOverlay), findsNothing);
    expect(interactionsRepo.markedViewedIds, ['hug-1']);
  });

  testWidgets('SettingsScreen persists profiles.reduce_motion toggle',
      (tester) async {
    final profileRepo = _TrackingProfileRepo()
      ..savedProfile = const UserProfile(
        id: 'u2',
        displayName: 'تسنيم',
        avatarType: AvatarType.girl,
        reduceMotion: false,
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(profileRepo),
          currentProfileProvider
              .overrideWith((ref) => profileRepo.fetchProfile('u2')),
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
    final toggle = find.widgetWithText(SwitchListTile, 'Reduce Motion');
    expect(toggle, findsOneWidget);

    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(profileRepo.savedProfile?.reduceMotion, isTrue);
  });
}
