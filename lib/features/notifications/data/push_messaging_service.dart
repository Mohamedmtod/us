import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../core/diagnostics/app_diagnostics.dart';
import '../../../data/repositories/notifications_repository.dart';

abstract class PushTokenBackend {
  Future<void> initialize();
  Future<void> requestPermission();
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;
}

class FirebasePushBackend implements PushTokenBackend {
  @override
  Future<void> initialize() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  }

  @override
  Future<void> requestPermission() async {
    await FirebaseMessaging.instance.requestPermission();
  }

  /// FCM *registration token* (what FCM HTTP v1 `message.token` requires).
  ///
  /// firebase_messaging 17.x also offers `register()`/`onRegistered`, but those
  /// return the Firebase Installation ID (FID) for "direct-send" messaging,
  /// which `push-dispatch` (FCM HTTP v1, `message.token`) cannot target. The
  /// older `getToken()`/`onTokenRefresh` are marked deprecated yet are the
  /// documented way to obtain the registration token, so we use them on purpose.
  @override
  Future<String?> getToken() async {
    // ignore: deprecated_member_use
    return FirebaseMessaging.instance.getToken();
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => FirebaseMessaging.instance.onTokenRefresh;
}

/// Registers FCM tokens on Android while preserving In-App/Local notifications
/// only on iOS per `ADR-ENV-03`.
class PushMessagingService {
  PushMessagingService({
    required this.repository,
    PushTokenBackend? backend,
    this.platformOverride,
    this.isWebOverride,
    this.onError,
  }) : _backend = backend ?? FirebasePushBackend();

  final NotificationsRepository repository;
  final PushTokenBackend _backend;
  final TargetPlatform? platformOverride;
  final bool? isWebOverride;

  /// Reports registration failures (sanitized by the diagnostics service).
  final ErrorReporter? onError;

  bool get isAndroidRemotePushSupported {
    final isWeb = isWebOverride ?? kIsWeb;
    final platform = platformOverride ?? defaultTargetPlatform;
    return !isWeb && platform == TargetPlatform.android;
  }

  Future<String?> registerDeviceTokenIfSupported(String? userId) async {
    if (userId == null || !isAndroidRemotePushSupported) {
      return null;
    }
    var step = 'initialize';
    try {
      await _backend.initialize();
      step = 'requestPermission';
      await _backend.requestPermission();
      step = 'getToken';
      final token = await _backend.getToken();
      if (token == null || token.trim().isEmpty) {
        debugPrint('[push] no FCM token returned (step=$step)');
        return null;
      }
      step = 'upsertDeviceToken';
      await repository.upsertDeviceToken(
        userId: userId,
        platform: 'android',
        token: token,
      );
      return token;
    } catch (e, st) {
      try {
        onError?.call('push.register_token.$step', e, st);
      } catch (_) {}
      // Never log the token itself; only the failing step and error type.
      debugPrint('[push] token registration failed at step=$step: '
          '${e.runtimeType}: $e');
      return null;
    }
  }

  Stream<String> get onTokenRefresh => _backend.onTokenRefresh;
}
