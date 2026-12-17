import 'package:between_us/data/models/notification_preferences_model.dart';
import 'package:between_us/data/repositories/notifications_repository.dart';
import 'package:between_us/features/notifications/data/push_messaging_service.dart';
import 'package:between_us/shared/widgets/in_app_banner_overlay.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeNotificationsRepo implements NotificationsRepository {
  final List<({String userId, String platform, String token})> savedTokens = [];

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
  }) async {
    savedTokens.add((userId: userId, platform: platform, token: token));
  }

  @override
  Future<NotificationPreferences> upsertPreferences(
    NotificationPreferences prefs,
  ) async =>
      prefs;
}

class _FakePushBackend implements PushTokenBackend {
  bool initialized = false;
  bool permissionRequested = false;

  @override
  Future<String?> getToken() async => 'fcm_token_android_123';

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Future<void> requestPermission() async {
    permissionRequested = true;
  }
}

void main() {
  group('NotificationPreferences', () {
    test('uses contract defaults and serializes cleanly', () {
      final defaults = NotificationPreferences.defaultsFor('u1');
      expect(defaults.notesEnabled, isTrue);
      expect(defaults.interactionsEnabled, isTrue);
      expect(defaults.statusNotificationsEnabled, isFalse);

      final parsed = NotificationPreferences.fromJson({
        'user_id': 'u1',
        'notes_enabled': false,
        'interactions_enabled': true,
        'status_notifications_enabled': true,
      });
      expect(parsed.notesEnabled, isFalse);
      expect(parsed.statusNotificationsEnabled, isTrue);
      expect(parsed.toUpsertJson()['user_id'], 'u1');
    });
  });

  group('PushMessagingService (ADR-ENV-03)', () {
    test('registers FCM token on Android only', () async {
      final repo = _FakeNotificationsRepo();
      final backend = _FakePushBackend();
      final androidService = PushMessagingService(
        repository: repo,
        backend: backend,
        platformOverride: TargetPlatform.android,
        isWebOverride: false,
      );

      final token = await androidService.registerDeviceTokenIfSupported('u1');
      expect(token, 'fcm_token_android_123');
      expect(backend.initialized, isTrue);
      expect(backend.permissionRequested, isTrue);
      expect(repo.savedTokens.single.platform, 'android');
      expect(repo.savedTokens.single.token, 'fcm_token_android_123');
    });

    test('skips remote FCM registration on iOS per ADR-ENV-03', () async {
      final repo = _FakeNotificationsRepo();
      final backend = _FakePushBackend();
      final iosService = PushMessagingService(
        repository: repo,
        backend: backend,
        platformOverride: TargetPlatform.iOS,
        isWebOverride: false,
      );

      final token = await iosService.registerDeviceTokenIfSupported('u1');
      expect(token, isNull);
      expect(backend.initialized, isFalse);
      expect(repo.savedTokens, isEmpty);
    });
  });

  group('InAppBannerDeduplicator', () {
    test('ignores initial baseline and duplicate IDs, emits new IDs once', () {
      final dedupe = InAppBannerDeduplicator();
      expect(dedupe.shouldShowEvent('m1'), isFalse);
      expect(dedupe.shouldShowEvent('m1'), isFalse);
      expect(dedupe.shouldShowEvent('m2'), isTrue);
      expect(dedupe.shouldShowEvent('m2'), isFalse);
      expect(dedupe.shouldShowEvent('m3'), isTrue);
    });
  });
}
