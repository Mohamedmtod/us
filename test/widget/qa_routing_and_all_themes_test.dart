import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/routing/routes.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/datasources/local_storage.dart';
import 'package:between_us/features/home/presentation/home_screen.dart';
import 'package:between_us/features/widget_sync/data/home_widget_service.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/character_scene_provider.dart';
import 'package:between_us/providers/couple_provider.dart';
import 'package:between_us/providers/interactions_provider.dart';
import 'package:between_us/providers/locale_provider.dart';
import 'package:between_us/providers/messages_provider.dart';
import 'package:between_us/providers/notifications_provider.dart';
import 'package:between_us/providers/partner_status_provider.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:between_us/providers/user_status_provider.dart';
import 'package:between_us/providers/widget_payload_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/qa_fixtures.dart';
import '../helpers/screen_harness.dart';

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

class _NoOpWidgetService extends HomeWidgetService {
  _NoOpWidgetService() : super(adapter: _NoOpAdapter());
}

List<Override> _qaOverrides({
  required AppThemePreset preset,
}) {
  final boy = QaFixtures.boyProfile();
  final girl = QaFixtures.girlProfile();
  final couple = QaFixtures.activeCouple();
  final myStatus = QaFixtures.sampleStatus(
    userId: boy.id,
    coupleId: couple.id,
    activity: ActivityId.coding,
    mood: MoodId.happy,
    availability: AvailabilityId.canCall,
  );
  final partnerStatus = QaFixtures.sampleStatus(
    userId: girl.id,
    coupleId: couple.id,
    activity: ActivityId.studying,
    mood: MoodId.calm,
    availability: AvailabilityId.available,
  );
  final statusRepo = StubStatusRepo()..status = myStatus;

  return [
    themePresetProvider.overrideWith((ref) => ThemePresetNotifier(preset)),
    localeProvider.overrideWith((ref) => const Locale('ar')),
    currentUserIdProvider.overrideWithValue(boy.id),
    homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
    notificationsRepositoryProvider.overrideWithValue(StubNotificationsRepo()),
    currentCoupleProvider.overrideWith((ref) async => couple),
    currentProfileProvider.overrideWith((ref) async => boy),
    partnerProfileProvider.overrideWith((ref) async => girl),
    partnerStatusProvider.overrideWith((ref) => Stream.value(partnerStatus)),
    userStatusProvider.overrideWith(
      (ref) => UserStatusNotifier(
        repo: statusRepo,
        storage: LocalStatusStorage(),
        userId: boy.id,
        coupleId: couple.id,
      ),
    ),
    messagesProvider
        .overrideWith((ref) => Stream.value([QaFixtures.sampleMessage()])),
    interactionsProvider.overrideWith(
      (ref) => Stream.value([
        QaFixtures.sampleInteraction(
          type: InteractionType.hug,
          status: InteractionRequestStatus.accepted,
          viewedAt: DateTime.utc(2026, 12, 20, 11, 59),
        ),
      ]),
    ),
    characterManifestKeysProvider.overrideWith(
      (ref) async => const {
        'boy_base',
        'girl_base',
        'boy_coding_normal',
        'girl_studying_normal',
      },
    ),
  ];
}

void main() {
  test('routerProvider registers all 15 expected application routes', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(routerProvider);

    final paths = router.configuration.routes
        .whereType<GoRoute>()
        .map((r) => r.path)
        .toSet();

    expect(
      paths,
      containsAll({
        '/',
        '/splash',
        '/intro',
        '/auth/login',
        '/auth/signup',
        '/auth/reset_password',
        '/onboarding/display_name',
        '/onboarding/character_select',
        '/pairing/create',
        '/pairing/join',
        '/home',
        '/welcome_envelope',
        '/settings',
        '/widget_settings',
        '/profile',
        '/notifications',
        '/sweet_jar',
        '/interaction_detail/:id',
      }),
    );
  });

  testWidgets(
      'HomeScreen renders under all 11 themes at 375px / 1.6x AR RTL without overflow',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final preset in AppThemePreset.values) {
      final theme = AppTheme.forPreset(preset);
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey('qa_theme_${preset.id}'),
          overrides: _qaOverrides(preset: preset),
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: theme,
            darkTheme: theme,
            themeMode: preset.isLight ? ThemeMode.light : ThemeMode.dark,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: const Size(375, 812),
                textScaler: const TextScaler.linear(1.6),
              ),
              child: child!,
            ),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.takeException(),
        isNull,
        reason: 'Overflow or exception in HomeScreen under preset=${preset.id}',
      );
      final dir = Directionality.of(
        tester.element(find.byType(Scaffold).first),
      );
      expect(dir, TextDirection.rtl, reason: 'preset=${preset.id}');
    }
  });
}
