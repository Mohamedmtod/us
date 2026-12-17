import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/constants/quick_presets.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/datasources/local_storage.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/data/models/notification_preferences_model.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/data/repositories/notifications_repository.dart';
import 'package:between_us/data/repositories/status_repository.dart';
import 'package:between_us/features/characters/presentation/character_renderer.dart';
import 'package:between_us/features/home/presentation/home_screen.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _StubStatusRepository implements StatusRepository {
  UserStatus _status = const UserStatus(userId: 'u1', coupleId: 'c1');

  @override
  Future<UserStatus?> fetchMyStatus(String userId) async => _status;

  @override
  Future<UserStatus?> fetchPartnerStatus() async => null;

  @override
  Future<UserStatus> updateActivity({
    required ActivityId activity,
    DateTime? expiresAt,
  }) async {
    _status = _status.copyWith(activityId: activity);
    return _status;
  }

  @override
  Future<UserStatus> updateMood(MoodId mood) async {
    _status = _status.copyWith(moodId: mood);
    return _status;
  }

  @override
  Future<UserStatus> updateAvailability(AvailabilityId availability) async {
    _status = _status.copyWith(availabilityId: availability);
    return _status;
  }

  @override
  Future<UserStatus> applyPreset(QuickPresetId preset) async {
    _status = _status.copyWith(
      activityId: preset.activity,
      moodId: preset.mood,
      availabilityId: preset.availability,
    );
    return _status;
  }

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
  testWidgets('HomeScreen renders 3D status selectors & presets in Arabic RTL', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const myProfile = UserProfile(
      id: 'u1',
      displayName: 'Mohamed',
      avatarType: AvatarType.boy,
    );
    const partnerProfile = UserProfile(
      id: 'u2',
      displayName: 'Tasbeeh',
      avatarType: AvatarType.girl,
    );
    const couple = Couple(id: 'c1', memberOne: 'u1', memberTwo: 'u2');
    final partnerStatus = UserStatus(
      userId: 'u2',
      coupleId: 'c1',
      activityId: ActivityId.studying,
      moodId: MoodId.missingYou,
      availabilityId: AvailabilityId.replyLater,
      updatedAt: DateTime.now().toUtc(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
          notificationsRepositoryProvider
              .overrideWithValue(_StubNotificationsRepo()),
          currentUserIdProvider.overrideWithValue('u1'),
          messagesProvider.overrideWith((ref) => Stream.value(const [])),
          interactionsProvider.overrideWith((ref) => Stream.value(const [])),
          currentProfileProvider.overrideWith((ref) async => myProfile),
          partnerProfileProvider.overrideWith((ref) async => partnerProfile),
          currentCoupleProvider.overrideWith((ref) async => couple),
          partnerStatusProvider.overrideWith((ref) => Stream.value(partnerStatus)),
          userStatusProvider.overrideWith(
            (ref) => UserStatusNotifier(
              repo: _StubStatusRepository(),
              storage: LocalStatusStorage(),
              userId: 'u1',
              coupleId: 'c1',
            ),
          ),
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
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('داخل أنام'), findsOneWidget);
    expect(find.text('في الشغل'), findsWidgets);
    expect(find.text('حزين'), findsOneWidget);
    expect(find.text('مشغول شوية'), findsOneWidget);
    expect(find.text('Tasbeeh'), findsOneWidget);
    expect(find.text('لسه دلوقتي'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.ensureVisible(find.text('حزين'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('حزين'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('رايق · حزين'), findsOneWidget);
  });

  testWidgets('HomeScreen fits 375px phone in Light mode without overflow', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const myProfile = UserProfile(
      id: 'u1',
      displayName: 'Mohamed',
      avatarType: AvatarType.boy,
    );
    const partnerProfile = UserProfile(
      id: 'u2',
      displayName: 'Tasbeeh',
      avatarType: AvatarType.girl,
    );
    const couple = Couple(id: 'c1', memberOne: 'u1', memberTwo: 'u2');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
          notificationsRepositoryProvider
              .overrideWithValue(_StubNotificationsRepo()),
          currentUserIdProvider.overrideWithValue('u1'),
          messagesProvider.overrideWith((ref) => Stream.value(const [])),
          interactionsProvider.overrideWith((ref) => Stream.value(const [])),
          currentProfileProvider.overrideWith((ref) async => myProfile),
          partnerProfileProvider.overrideWith((ref) async => partnerProfile),
          currentCoupleProvider.overrideWith((ref) async => couple),
          partnerStatusProvider.overrideWith((ref) => Stream.value(null)),
          userStatusProvider.overrideWith(
            (ref) => UserStatusNotifier(
              repo: _StubStatusRepository(),
              storage: LocalStatusStorage(),
              userId: 'u1',
              coupleId: 'c1',
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          supportedLocales: const [Locale('ar'), Locale('en')],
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
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Mohamed'), findsOneWidget);
    expect(find.text('Tasbeeh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HomeScreen displays Together scene when both partners are studying', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const myProfile = UserProfile(
      id: 'u1',
      displayName: 'Mohamed',
      avatarType: AvatarType.boy,
    );
    const partnerProfile = UserProfile(
      id: 'u2',
      displayName: 'Tasbeeh',
      avatarType: AvatarType.girl,
    );
    const couple = Couple(id: 'c1', memberOne: 'u1', memberTwo: 'u2');
    final myStudying = UserStatus(
      userId: 'u1',
      coupleId: 'c1',
      activityId: ActivityId.studying,
      moodId: MoodId.normal,
      availabilityId: AvailabilityId.replyLater,
      updatedAt: DateTime.now().toUtc(),
    );
    final partnerStudying = UserStatus(
      userId: 'u2',
      coupleId: 'c1',
      activityId: ActivityId.studying,
      moodId: MoodId.missingYou,
      availabilityId: AvailabilityId.replyLater,
      updatedAt: DateTime.now().toUtc(),
    );

    final repo = _StubStatusRepository().._status = myStudying;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
          notificationsRepositoryProvider
              .overrideWithValue(_StubNotificationsRepo()),
          currentUserIdProvider.overrideWithValue('u1'),
          messagesProvider.overrideWith((ref) => Stream.value(const [])),
          interactionsProvider.overrideWith((ref) => Stream.value(const [])),
          currentProfileProvider.overrideWith((ref) async => myProfile),
          partnerProfileProvider.overrideWith((ref) async => partnerProfile),
          currentCoupleProvider.overrideWith((ref) async => couple),
          characterManifestKeysProvider.overrideWith(
            (ref) async => {'together_studying', 'boy_base', 'girl_base'},
          ),
          partnerStatusProvider.overrideWith(
            (ref) => Stream.value(partnerStudying),
          ),
          userStatusProvider.overrideWith(
            (ref) => UserStatusNotifier(
              repo: repo,
              storage: LocalStatusStorage(),
              userId: 'u1',
              coupleId: 'c1',
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('en'),
          supportedLocales: const [Locale('ar'), Locale('en')],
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
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(TogetherCharacterRenderer), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Mohamed'), findsOneWidget);
    expect(find.text('Tasbeeh'), findsOneWidget);
  });

  testWidgets('NoteSpeechBubble over one partner keeps both CharacterRenderers vertically aligned',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = _StubStatusRepository();
    const myProfile = UserProfile(
      id: 'u1',
      displayName: 'Tasbeeh',
      avatarType: AvatarType.girl,
    );
    const partnerProfile = UserProfile(
      id: 'u2',
      displayName: 'Mohamed',
      avatarType: AvatarType.boy,
    );
    const couple = Couple(id: 'c1', memberOne: 'u1', memberTwo: 'u2');
    final partnerStatus = UserStatus(
      userId: 'u2',
      coupleId: 'c1',
      activityId: ActivityId.relaxing,
      moodId: MoodId.upset,
      updatedAt: DateTime.now().toUtc(),
    );
    final freshNote = LittleNote(
      id: 'n1',
      coupleId: 'c1',
      senderId: 'u2',
      content: 'وحشتيني أوي 🤍',
      createdAt: DateTime.now().toUtc(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
          notificationsRepositoryProvider
              .overrideWithValue(_StubNotificationsRepo()),
          currentUserIdProvider.overrideWithValue('u1'),
          messagesProvider.overrideWith((ref) => Stream.value([freshNote])),
          interactionsProvider.overrideWith((ref) => Stream.value(const [])),
          currentProfileProvider.overrideWith((ref) async => myProfile),
          partnerProfileProvider.overrideWith((ref) async => partnerProfile),
          currentCoupleProvider.overrideWith((ref) async => couple),
          characterManifestKeysProvider.overrideWith(
            (ref) async => {'boy_base', 'girl_base'},
          ),
          partnerStatusProvider.overrideWith(
            (ref) => Stream.value(partnerStatus),
          ),
          userStatusProvider.overrideWith(
            (ref) => UserStatusNotifier(
              repo: repo,
              storage: LocalStatusStorage(),
              userId: 'u1',
              coupleId: 'c1',
            ),
          ),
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
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('وحشتيني أوي 🤍'), findsNWidgets(2));
    final charFinder = find.byType(CharacterRenderer);
    expect(charFinder, findsNWidgets(2));
    final topA = tester.getTopLeft(charFinder.at(0)).dy;
    final topB = tester.getTopLeft(charFinder.at(1)).dy;
    expect((topA - topB).abs(), lessThan(0.5));
  });
}
