import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/constants/quick_presets.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/datasources/local_storage.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/data/repositories/status_repository.dart';
import 'package:between_us/features/home/presentation/home_screen.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/couple_provider.dart';
import 'package:between_us/providers/partner_status_provider.dart';
import 'package:between_us/providers/user_status_provider.dart';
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
    await tester.pumpAndSettle();

    expect(find.text('داخل أنام 🌙'), findsOneWidget);
    expect(find.text('في العمل 💼'), findsOneWidget);
    expect(find.text('حزين'), findsOneWidget);
    expect(find.text('مش عايز إزعاج'), findsOneWidget);
    expect(find.text('Tasbeeh'), findsOneWidget);
    expect(find.text('لسه دلوقتي'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حزين'));
    await tester.pumpAndSettle();
    expect(find.text('مسترخي · حزين'), findsOneWidget);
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
    await tester.pumpAndSettle();

    expect(find.text('Mohamed'), findsOneWidget);
    expect(find.text('Tasbeeh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
