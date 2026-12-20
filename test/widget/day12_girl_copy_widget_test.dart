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
import 'package:between_us/data/repositories/status_repository.dart';
import 'package:between_us/data/repositories/sweet_jar_repository.dart';
import 'package:between_us/features/home/presentation/home_screen.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

class _StubSweetJarRepo implements SweetJarRepository {
  _StubSweetJarRepo(this.notes);
  final List<SweetJarNote> notes;

  @override
  Future<List<SweetJarNote>> fetchNotes(String coupleId) async => notes;

  @override
  Future<SweetJarNote> createNote({
    required String coupleId,
    required SweetJarCategory category,
    required String content,
  }) =>
      throw UnimplementedError();

  @override
  Future<SweetJarNote> updateNote({
    required String noteId,
    required SweetJarCategory category,
    required String content,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> deleteNote(String noteId) async {}

  @override
  RealtimeChannel subscribeToNotes({
    required String coupleId,
    required void Function() onChanged,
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
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'HomeScreen and LittleNotesSection render Girl-addressed Egyptian copy for AvatarType.girl',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    const myStatus = UserStatus(
      userId: 'u_girl',
      coupleId: 'c1',
      activityId: ActivityId.studying,
      moodId: MoodId.normal,
    );
    const partnerStatus = UserStatus(
      userId: 'u_boy',
      coupleId: 'c1',
      activityId: ActivityId.working,
      moodId: MoodId.normal,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('u_girl'),
          currentCoupleProvider.overrideWith(
            (ref) async => const Couple(
              id: 'c1',
              memberOne: 'u_boy',
              memberTwo: 'u_girl',
            ),
          ),
          currentProfileProvider.overrideWith(
            (ref) async => const UserProfile(
              id: 'u_girl',
              displayName: 'Tasbeeh',
              avatarType: AvatarType.girl,
            ),
          ),
          partnerProfileProvider.overrideWith(
            (ref) async => const UserProfile(
              id: 'u_boy',
              displayName: 'Mohamed',
              avatarType: AvatarType.boy,
            ),
          ),
          statusRepositoryProvider.overrideWithValue(_StubStatusRepo(myStatus)),
          userStatusProvider.overrideWith(
            (ref) => UserStatusNotifier(
              repo: _StubStatusRepo(myStatus),
              storage: LocalStatusStorage(),
              userId: 'u_girl',
              coupleId: 'c1',
            ),
          ),
          partnerStatusProvider
              .overrideWith((ref) => Stream.value(partnerStatus)),
          interactionsRepositoryProvider
              .overrideWithValue(_StubInteractionsRepo()),
          interactionsProvider.overrideWith((ref) => const Stream.empty()),
          messagesRepositoryProvider.overrideWithValue(_StubMessagesRepo()),
          messagesProvider.overrideWith((ref) => Stream.value(const [])),
          coupleRepositoryProvider.overrideWithValue(_StubCoupleRepo()),
          homeWidgetServiceProvider.overrideWithValue(_NoOpWidgetService()),
          notificationsRepositoryProvider
              .overrideWithValue(_StubNotificationsRepo()),
          characterManifestKeysProvider.overrideWith(
            (ref) async => {'girl_base', 'boy_base', 'girl_studying_normal', 'boy_working_normal'},
          ),
          togetherModeEnabledProvider.overrideWith(
            (ref) => TogetherModeNotifier()..state = false,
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
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // Scroll down progressively through HomeScreen to ensure every section builds cleanly.
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('بتعملي إيه'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('بتعملي إيه'), findsOneWidget);
    expect(find.text('في الجامعة'), findsWidgets);
    expect(find.text('بنضّف البيت'), findsOneWidget);
    expect(find.text('ببرمج'), findsOneWidget);
    expect(find.text('بكتب واجبات'), findsOneWidget);
    expect(find.text('تقدري تردي؟'), findsOneWidget);
    expect(find.textContaining('داخلة أنام'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('ابعتيلي حاجة'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('ابعتيلي حاجة'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('مفيش رسايل صغيرة لسه 🤍'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('وحشتني 🤍'), findsOneWidget);
    expect(find.text('اشرب مية 💧'), findsOneWidget);
    expect(find.text('مبسوطة إنك في حياتي'), findsOneWidget);
    expect(find.text('مفيش رسايل صغيرة لسه 🤍'), findsOneWidget);

    final noteInput = tester.widget<TextField>(find.byType(TextField));
    expect(noteInput.decoration?.hintText, 'سيبيلي كلمة حلوة...');

    // Verify masculine counterparts for these user-facing selectors do NOT render.
    expect(find.text('بعمل إيه'), findsNothing);
    expect(find.text('في الشغل'), findsNothing);
    expect(find.text('تقدر ترد؟'), findsNothing);
    expect(find.text('ابعتلها حاجة'), findsNothing);
    expect(find.text('وحشتيني 🤍'), findsNothing);
    expect(find.text('مبسوط إنك في حياتي'), findsNothing);
  });

  testWidgets(
      'SweetJarScreen renders neutral delete confirmation and Girl-addressed input hint for AvatarType.girl',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final notes = [
      SweetJarNote(
        id: 'sj_girl_1',
        coupleId: 'c1',
        authorId: 'u_girl',
        category: SweetJarCategory.general,
        content: 'رسالة حلوة',
        createdAt: DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('u_girl'),
          currentCoupleProvider.overrideWith(
            (ref) async => const Couple(
              id: 'c1',
              memberOne: 'u_boy',
              memberTwo: 'u_girl',
            ),
          ),
          currentProfileProvider.overrideWith(
            (ref) async => const UserProfile(
              id: 'u_girl',
              displayName: 'Tasbeeh',
              avatarType: AvatarType.girl,
            ),
          ),
          partnerProfileProvider.overrideWith(
            (ref) async => const UserProfile(
              id: 'u_boy',
              displayName: 'Mohamed',
              avatarType: AvatarType.boy,
            ),
          ),
          sweetJarRepositoryProvider.overrideWithValue(_StubSweetJarRepo(notes)),
          sweetJarProvider.overrideWith((ref) => Stream.value(notes)),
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
          home: const SweetJarScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final deleteButton = find.byTooltip('حذف الرسالة دي من برطمان الكلام الحلو؟');
    expect(deleteButton, findsOneWidget);
    expect(
      find.byTooltip('تحذف الرسالة دي من برطمان الكلام الحلو؟'),
      findsNothing,
    );

    await tester.tap(deleteButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(
      find.text('حذف الرسالة دي من برطمان الكلام الحلو؟'),
      findsOneWidget,
    );
    expect(
      find.text('تحذف الرسالة دي من برطمان الكلام الحلو؟'),
      findsNothing,
    );

    await tester.tap(find.text('إلغاء'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    await tester.tap(find.byIcon(AppIcons.editNote));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    final jarField = tester.widget<TextField>(find.byType(TextField));
    expect(jarField.decoration?.hintText, 'سيبيلي كلمة حلوة نفتحها بعدين...');
  });
}
