import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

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

  @override
  Future<String?> getToken() async {
    final nextToken = FirebaseMessaging.instance.onRegistered.first.timeout(
      const Duration(seconds: 10),
    );
    await FirebaseMessaging.instance.register();
    return nextToken;
  }

  @override
  Stream<String> get onTokenRefresh => FirebaseMessaging.instance.onRegistered;
}

/// Registers FCM tokens on Android while preserving In-App/Local notifications
/// only on iOS per `ADR-ENV-03`.
class PushMessagingService {
  PushMessagingService({
    required this.repository,
    PushTokenBackend? backend,
    this.platformOverride,
    this.isWebOverride,
  }) : _backend = backend ?? FirebasePushBackend();

  final NotificationsRepository repository;
  final PushTokenBackend _backend;
  final TargetPlatform? platformOverride;
  final bool? isWebOverride;

  bool get isAndroidRemotePushSupported {
    final isWeb = isWebOverride ?? kIsWeb;
    final platform = platformOverride ?? defaultTargetPlatform;
    return !isWeb && platform == TargetPlatform.android;
  }

  Future<String?> registerDeviceTokenIfSupported(String? userId) async {
    if (userId == null || !isAndroidRemotePushSupported) {
      return null;
    }
    try {
      await _backend.initialize();
      await _backend.requestPermission();
      final token = await _backend.getToken();
      if (token == null || token.trim().isEmpty) return null;
      await repository.upsertDeviceToken(
        userId: userId,
        platform: 'android',
        token: token,
      );
      return token;
    } catch (_) {
      return null;
    }
  }

  Stream<String> get onTokenRefresh => _backend.onTokenRefresh;
}
