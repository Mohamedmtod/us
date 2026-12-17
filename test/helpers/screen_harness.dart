import 'dart:async';

import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/constants/quick_presets.dart';
import 'package:between_us/core/constants/sweet_jar_categories.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/datasources/local_storage.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/data/models/notification_preferences_model.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/models/sweet_jar_note_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/data/repositories/auth_repository.dart';
import 'package:between_us/data/repositories/notifications_repository.dart';
import 'package:between_us/data/repositories/profile_repository.dart';
import 'package:between_us/data/repositories/status_repository.dart';
import 'package:between_us/data/repositories/sweet_jar_repository.dart';
import 'package:between_us/features/widget_sync/data/home_widget_service.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/character_scene_provider.dart';
import 'package:between_us/providers/couple_provider.dart';
import 'package:between_us/providers/interactions_provider.dart';
import 'package:between_us/providers/messages_provider.dart';
import 'package:between_us/providers/notifications_provider.dart';
import 'package:between_us/providers/partner_status_provider.dart';
import 'package:between_us/providers/sweet_jar_provider.dart';
import 'package:between_us/providers/user_status_provider.dart';
import 'package:between_us/providers/widget_payload_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Deliberately hostile display text: long Arabic with emoji and a long Latin
/// name (no spaces) to stress wrapping/ellipsis at 375px and 1.6x text.
const longArabicName = 'تسبيح الجميلة جدًا جدًا جدًا ❤️🌙✨';
const longLatinName = 'Mohamed_Alaa_Abdelmoneim_Mahmoud_The_Third';
const longNoteText =
    'وحشتني جدًا جدًا ❤️ وعايزك تعرف إن كل يوم بيعدّي من غيرك بحس إنه أطول '
    'من اللي قبله، وإن وجودك في حياتي هو أحلى حاجة حصلتلي 🌙✨ '
    'Missing you more than words can say, my favourite person in the world 💜';

class FakeAuthRepo implements AuthRepository {
  FakeAuthRepo({this.signedIn = true});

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

class StubProfileRepo implements ProfileRepository {
  @override
  Future<UserProfile?> fetchProfile(String userId) async => null;

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async => profile;
}

class StubStatusRepo implements StatusRepository {
  UserStatus status = const UserStatus(userId: 'u1', coupleId: 'c1');

  @override
  Future<UserStatus?> fetchMyStatus(String userId) async => status;

  @override
  Future<UserStatus?> fetchPartnerStatus() async => null;

  @override
  Future<UserStatus> updateActivity({
    required ActivityId activity,
    DateTime? expiresAt,
  }) async =>
      status = status.copyWith(activityId: activity);

  @override
  Future<UserStatus> updateMood(MoodId mood) async =>
      status = status.copyWith(moodId: mood);

  @override
  Future<UserStatus> updateAvailability(AvailabilityId availability) async =>
      status = status.copyWith(availabilityId: availability);

  @override
  Future<UserStatus> applyPreset(QuickPresetId preset) async =>
      status = status.copyWith(
        activityId: preset.activity,
        moodId: preset.mood,
        availabilityId: preset.availability,
      );

  @override
  Future<UserStatus> syncFullStatus(UserStatus s) async => s;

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

class StubNotificationsRepo implements NotificationsRepository {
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

class StubSweetJarRepo implements SweetJarRepository {
  @override
  Future<List<SweetJarNote>> fetchNotes(String coupleId) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class NoOpWidgetService extends HomeWidgetService {
  NoOpWidgetService() : super(adapter: _NoOpAdapter());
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

/// Status notifier that starts in the "saved offline, pending sync" state.
class OfflineStatusNotifier extends UserStatusNotifier {
  OfflineStatusNotifier()
      : super(
          repo: StubStatusRepo(),
          storage: LocalStatusStorage(),
          userId: 'u1',
          coupleId: 'c1',
        ) {
    state = state.copyWith(isOffline: true, hasPendingSync: true);
  }

  @override
  Future<void> syncFromServerOrFlushPending() async {}
}

class HarnessData {
  HarnessData({
    this.couple = const Couple(
      id: 'c1',
      memberOne: 'u1',
      memberTwo: 'u2',
      inviteCode: 'ABCD2345',
      welcomeMessage: longNoteText,
    ),
    this.me = const UserProfile(
      id: 'u1',
      displayName: longArabicName,
      avatarType: AvatarType.girl,
    ),
    this.partner = const UserProfile(
      id: 'u2',
      displayName: longLatinName,
      avatarType: AvatarType.boy,
    ),
    this.signedIn = true,
    this.profileHangs = false,
    this.offline = false,
    this.togetherScene = false,
    List<CoupleInteraction>? interactions,
    List<LittleNote>? notes,
    List<SweetJarNote>? jarNotes,
  })  : interactions = interactions ??
            [
              CoupleInteraction(
                id: 'i1',
                coupleId: 'c1',
                senderId: 'u2',
                receiverId: 'u1',
                interactionType: InteractionType.thinkingOfYou,
                createdAt: DateTime.now().toUtc(),
                viewedAt: DateTime.now().toUtc(),
              ),
            ],
        notes = notes ??
            [
              LittleNote(
                id: 'n1',
                coupleId: 'c1',
                senderId: 'u2',
                content: longNoteText,
                createdAt: DateTime.now().toUtc(),
              ),
            ],
        jarNotes = jarNotes ??
            [
              SweetJarNote(
                id: 'j1',
                coupleId: 'c1',
                authorId: 'u2',
                category: SweetJarCategory.missMe,
                content: longNoteText,
                createdAt: DateTime.now().toUtc(),
                updatedAt: DateTime.now().toUtc(),
              ),
              SweetJarNote(
                id: 'j2',
                coupleId: 'c1',
                authorId: 'u1',
                category: SweetJarCategory.morning,
                content: longNoteText,
                createdAt: DateTime.now().toUtc(),
                updatedAt: DateTime.now().toUtc(),
              ),
            ];

  final Couple? couple;
  final UserProfile? me;
  final UserProfile? partner;
  final bool signedIn;
  final bool profileHangs;
  final bool offline;
  final bool togetherScene;
  final List<CoupleInteraction> interactions;
  final List<LittleNote> notes;
  final List<SweetJarNote> jarNotes;

  List<Override> get overrides {
    final studying = UserStatus(
      userId: 'u2',
      coupleId: 'c1',
      activityId: ActivityId.studying,
      moodId: MoodId.missingYou,
      availabilityId: AvailabilityId.doNotDisturb,
      updatedAt: DateTime.now().toUtc().subtract(const Duration(hours: 7)),
    );
    return [
      authRepositoryProvider.overrideWithValue(FakeAuthRepo(signedIn: signedIn)),
      profileRepositoryProvider.overrideWithValue(StubProfileRepo()),
      currentCoupleProvider.overrideWith((ref) async => couple),
      currentProfileProvider.overrideWith(
        (ref) => profileHangs ? Completer<UserProfile?>().future : Future.value(me),
      ),
      partnerProfileProvider.overrideWith((ref) async => partner),
      partnerStatusProvider.overrideWith((ref) => Stream.value(studying)),
      interactionsProvider.overrideWith((ref) => Stream.value(interactions)),
      messagesProvider.overrideWith((ref) => Stream.value(notes)),
      sweetJarRepositoryProvider.overrideWithValue(StubSweetJarRepo()),
      sweetJarProvider.overrideWith((ref) => Stream.value(jarNotes)),
      notificationsRepositoryProvider.overrideWithValue(StubNotificationsRepo()),
      homeWidgetServiceProvider.overrideWithValue(NoOpWidgetService()),
      characterManifestKeysProvider.overrideWith(
        (ref) async => {
          'boy_base',
          'girl_base',
          if (togetherScene) 'together_studying',
        },
      ),
      userStatusProvider.overrideWith(
        (ref) => offline
            ? OfflineStatusNotifier()
            : UserStatusNotifier(
                repo: StubStatusRepo()
                  ..status = UserStatus(
                    userId: 'u1',
                    coupleId: 'c1',
                    activityId: togetherScene
                        ? ActivityId.studying
                        : ActivityId.relaxing,
                    moodId: MoodId.missingYou,
                    availabilityId: AvailabilityId.available,
                    updatedAt: DateTime.now().toUtc(),
                  ),
                storage: LocalStatusStorage(),
                userId: 'u1',
                coupleId: 'c1',
              ),
      ),
    ];
  }
}

/// Pumps [screen] inside the real app theme/localization, routed through a
/// GoRouter so `context.go/push` calls inside screens never crash tests.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required Locale locale,
  required Brightness brightness,
  double textScale = 1.0,
  Size size = const Size(375, 812),
  HarnessData? data,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = GoRouter(
    initialLocation: '/under-test',
    routes: [
      GoRoute(path: '/under-test', builder: (_, _) => screen),
      GoRoute(
        path: '/:rest(.*)',
        builder: (_, _) => const Scaffold(body: Text('OTHER_ROUTE')),
      ),
    ],
  );

  final isDark = brightness == Brightness.dark;
  final fontFamily = AppTheme.fontFamilyFor(locale);
  await tester.pumpWidget(
    ProviderScope(
      overrides: (data ?? HarnessData()).overrides,
      child: MaterialApp.router(
        theme: AppTheme.light(fontFamily: fontFamily),
        darkTheme: AppTheme.dark(fontFamily: fontFamily),
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        routerConfig: router,
      ),
    ),
  );
  // Several frames: providers resolve, animations start. Avoid pumpAndSettle
  // because ambience/breathing animations repeat forever.
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
