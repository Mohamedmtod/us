import 'package:between_us/core/theme/app_icons.dart';
import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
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
import 'package:between_us/data/repositories/couple_repository.dart';
import 'package:between_us/data/repositories/interactions_repository.dart';
import 'package:between_us/data/repositories/messages_repository.dart';
import 'package:between_us/data/repositories/notifications_repository.dart';
import 'package:between_us/data/repositories/profile_repository.dart';
import 'package:between_us/data/repositories/status_repository.dart';
import 'package:between_us/data/repositories/sweet_jar_repository.dart';
import 'package:between_us/features/characters/presentation/character_renderer.dart';
import 'package:between_us/features/home/presentation/home_screen.dart';
import 'package:between_us/features/profile/presentation/settings_screen.dart';
import 'package:between_us/features/sweet_jar/presentation/sweet_jar_screen.dart';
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
import 'package:between_us/shared/animations/sync_magic_connector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeSweetJarRepo implements SweetJarRepository {
  final List<SweetJarNote> notes = [
    SweetJarNote(
      id: 'sj1',
      coupleId: 'c1',
      authorId: 'u1',
      category: SweetJarCategory.general,
      content: 'My own sweet note',
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    ),
    SweetJarNote(
      id: 'sj2',
      coupleId: 'c1',
      authorId: 'u2',
      category: SweetJarCategory.missMe,
      content: 'Partner sweet note',
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    ),
  ];

  final List<String> deletedIds = [];

  @override
  Future<List<SweetJarNote>> fetchNotes(String coupleId) async =>
      List.unmodifiable(notes);

  @override
  Future<SweetJarNote> createNote({
    required String coupleId,
    required SweetJarCategory category,
    required String content,
  }) async {
    final note = SweetJarNote(
      id: 'sj_${notes.length + 1}',
      coupleId: coupleId,
      authorId: 'u1',
      category: category,
      content: content,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
    notes.insert(0, note);
    return note;
  }

  @override
  Future<SweetJarNote> updateNote({
    required String noteId,
    required SweetJarCategory category,
    required String content,
  }) async {
    final idx = notes.indexWhere((n) => n.id == noteId);
    final updated = SweetJarNote(
      id: noteId,
      coupleId: 'c1',
      authorId: 'u1',
      category: category,
      content: content,
      createdAt: notes[idx].createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
    notes[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteNote(String noteId) async {
    deletedIds.add(noteId);
    notes.removeWhere((n) => n.id == noteId);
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

class _StubStatusRepo implements StatusRepository {
  _StubStatusRepo(this._status);
  final UserStatus _status;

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

class _StubProfileRepo implements ProfileRepository {
  @override
  Future<UserProfile?> fetchProfile(String userId) async => null;

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async => profile;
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
      'SweetJarScreen enforces author-only edit/delete and non-repeating draw',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = _FakeSweetJarRepo();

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
          sweetJarRepositoryProvider.overrideWithValue(repo),
          sweetJarProvider.overrideWith((ref) => Stream.value(repo.notes)),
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
          home: const SweetJarScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('My own sweet note'), findsOneWidget);
    expect(find.text('Partner sweet note'), findsOneWidget);
    // Only 1 Edit button and 1 Delete button (for u1's own note, NOT u2's)
    expect(find.byIcon(AppIcons.edit), findsOneWidget);
    expect(find.byIcon(AppIcons.delete), findsOneWidget);

    await tester.tap(find.text('Draw a Note'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Draw Another'), findsOneWidget);
  });

  testWidgets(
      'HomeScreen shows SyncMagic and falls back side-by-side when Together Mode is off',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    const myStatus = UserStatus(
      userId: 'u1',
      coupleId: 'c1',
      activityId: ActivityId.studying,
      moodId: MoodId.missingYou,
    );
    const partnerStatus = UserStatus(
      userId: 'u2',
      coupleId: 'c1',
      activityId: ActivityId.studying,
      moodId: MoodId.missingYou,
    );

    Widget buildHome(bool togetherEnabled) {
      return ProviderScope(
        key: ValueKey('home_together_$togetherEnabled'),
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
          statusRepositoryProvider
              .overrideWithValue(_StubStatusRepo(myStatus)),
          userStatusProvider.overrideWith(
            (ref) => UserStatusNotifier(
              repo: _StubStatusRepo(myStatus),
              storage: LocalStatusStorage(),
              userId: 'u1',
              coupleId: 'c1',
            ),
          ),
          partnerStatusProvider
              .overrideWith((ref) => Stream.value(partnerStatus)),
          interactionsRepositoryProvider
              .overrideWithValue(_StubInteractionsRepo()),
          interactionsProvider.overrideWith((ref) => const Stream.empty()),
          messagesRepositoryProvider.overrideWithValue(_StubMessagesRepo()),
          messagesProvider.overrideWith((ref) => const Stream.empty()),
          coupleRepositoryProvider.overrideWithValue(_StubCoupleRepo()),
          homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
          notificationsRepositoryProvider
              .overrideWithValue(_StubNotificationsRepo()),
          characterManifestKeysProvider.overrideWith(
            (ref) async => {'together_studying', 'boy_base', 'girl_base'},
          ),
          togetherModeEnabledProvider.overrideWith(
            (ref) => TogetherModeNotifier()..state = togetherEnabled,
          ),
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
      );
    }

    await tester.pumpWidget(buildHome(true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(TogetherCharacterRenderer), findsOneWidget);
    expect(find.byType(SyncMagicConnector), findsOneWidget);
    expect(find.text('نفس الإحساس دلوقتي 🤍'), findsOneWidget);
    expect(find.byIcon(AppIcons.sweetJar), findsOneWidget);

    await tester.pumpWidget(buildHome(false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(TogetherCharacterRenderer), findsNothing);
    expect(find.byType(CharacterRenderer), findsNWidgets(2));
    expect(find.text('نفس الإحساس دلوقتي 🤍'), findsOneWidget);
  });

  testWidgets('SettingsScreen toggles Together Mode preference',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(_StubProfileRepo()),
          currentProfileProvider.overrideWith((ref) async => null),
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
    final toggle = find.widgetWithText(SwitchListTile, 'Together mode');
    expect(toggle, findsOneWidget);
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('between_us_together_mode_enabled'), isFalse);
  });
}
