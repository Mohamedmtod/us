import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/notification_preferences_model.dart';
import '../data/repositories/notifications_repository.dart';
import '../features/notifications/data/push_messaging_service.dart';
import 'auth_provider.dart';
import 'supabase_provider.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(supabaseClientProvider)),
);

final pushMessagingServiceProvider = Provider<PushMessagingService>(
  (ref) => PushMessagingService(
    repository: ref.watch(notificationsRepositoryProvider),
  ),
);

class NotificationPrefsNotifier
    extends StateNotifier<NotificationPreferences> {
  NotificationPrefsNotifier({
    required this.repository,
    required String? userId,
  })  : _userId = userId,
        super(NotificationPreferences.defaultsFor(userId ?? '')) {
    if (userId != null) {
      _load(userId);
    }
  }

  final NotificationsRepository repository;
  final String? _userId;

  Future<void> _load(String userId) async {
    try {
      final loaded = await repository.fetchPreferences(userId);
      if (mounted) state = loaded;
    } catch (_) {}
  }

  Future<void> updatePreferences({
    bool? notesEnabled,
    bool? interactionsEnabled,
    bool? statusNotificationsEnabled,
  }) async {
    if (_userId == null) return;
    final previous = state;
    final updated = state.copyWith(
      notesEnabled: notesEnabled,
      interactionsEnabled: interactionsEnabled,
      statusNotificationsEnabled: statusNotificationsEnabled,
    );
    state = updated;
    try {
      final saved = await repository.upsertPreferences(updated);
      if (mounted) state = saved;
    } catch (_) {
      if (mounted) state = previous;
      rethrow;
    }
  }
}

/// Selective notification preferences independent of `availability_id`.
final notificationPrefsProvider = StateNotifierProvider<
    NotificationPrefsNotifier, NotificationPreferences>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  return NotificationPrefsNotifier(
    repository: ref.watch(notificationsRepositoryProvider),
    userId: userId,
  );
});

/// Registers the Android FCM token into `device_tokens` (returns `null` on iOS per ADR-ENV-03).
final deviceTokenProvider = FutureProvider<String?>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  return ref
      .watch(pushMessagingServiceProvider)
      .registerDeviceTokenIfSupported(userId);
});
