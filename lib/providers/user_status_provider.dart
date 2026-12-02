import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/activity_ids.dart';
import '../core/constants/availability_ids.dart';
import '../core/constants/mood_ids.dart';
import '../core/constants/quick_presets.dart';
import '../core/utils/expiration_helper.dart';
import '../data/datasources/local_storage.dart';
import '../data/models/status_model.dart';
import '../data/repositories/status_repository.dart';
import 'auth_provider.dart';
import 'couple_provider.dart';
import 'diagnostics_provider.dart';
import 'notifications_provider.dart';
import 'supabase_provider.dart';

final statusRepositoryProvider = Provider<StatusRepository>(
  (ref) => StatusRepository(ref.watch(supabaseClientProvider)),
);

final localStatusStorageProvider = Provider<LocalStatusStorage>(
  (ref) => LocalStatusStorage(),
);

class UserStatusState {
  const UserStatusState({
    required this.status,
    this.isOffline = false,
    this.hasPendingSync = false,
    this.isSyncing = false,
    this.errorMessage,
  });

  final UserStatus? status;
  final bool isOffline;
  final bool hasPendingSync;
  final bool isSyncing;
  final String? errorMessage;

  UserStatusState copyWith({
    UserStatus? status,
    bool? isOffline,
    bool? hasPendingSync,
    bool? isSyncing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return UserStatusState(
      status: status ?? this.status,
      isOffline: isOffline ?? this.isOffline,
      hasPendingSync: hasPendingSync ?? this.hasPendingSync,
      isSyncing: isSyncing ?? this.isSyncing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages user's 3 independent status dimensions with offline caching & sync.
class UserStatusNotifier extends StateNotifier<UserStatusState> {
  UserStatusNotifier({
    required this.repo,
    required this.storage,
    required String? userId,
    required String? coupleId,
    this.onRemoteSynced,
    this.errorReporter,
    this.retryInterval = const Duration(seconds: 15),
  })  : _userId = userId,
        _coupleId = coupleId,
        super(
          UserStatusState(
            status: (userId != null && coupleId != null)
                ? UserStatus(userId: userId, coupleId: coupleId)
                : null,
          ),
        ) {
    if (_userId != null && _coupleId != null) {
      unawaited(_initialize());
    }
  }

  final StatusRepository repo;
  final LocalStatusStorage storage;
  final String? _userId;
  final String? _coupleId;
  final Future<void> Function()? onRemoteSynced;

  /// Reports sync failures (offline is expected, so these are warnings).
  final ErrorReporter? errorReporter;

  void _fail(String operation, Object error, StackTrace stack) {
    try {
      errorReporter?.call(operation, error, stack);
    } catch (_) {}
  }

  /// While changes are saved locally but not yet synced, retry on this
  /// cadence so recovery does not depend on the user pulling to refresh.
  final Duration retryInterval;
  Timer? _retryTimer;

  @override
  set state(UserStatusState value) {
    super.state = value;
    _updateRetry(value);
  }

  void _updateRetry(UserStatusState value) {
    if (value.hasPendingSync) {
      _retryTimer ??= Timer.periodic(retryInterval, (_) {
        if (!mounted) return;
        if (!state.hasPendingSync) {
          _stopRetry();
        } else if (!state.isSyncing) {
          unawaited(syncFromServerOrFlushPending());
        }
      });
    } else {
      _stopRetry();
    }
  }

  void _stopRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  @override
  void dispose() {
    _stopRetry();
    super.dispose();
  }

  Future<void> _initialize() async {
    final userId = _userId;
    final coupleId = _coupleId;
    if (userId == null || coupleId == null) return;

    final cached = await storage.loadMyStatus(userId);
    final pending = await storage.hasPendingSync(userId);
    if (!mounted) return;
    if (cached != null) {
      state = state.copyWith(status: cached, hasPendingSync: pending);
    }

    await syncFromServerOrFlushPending();
  }

  Future<void> syncFromServerOrFlushPending() async {
    final userId = _userId;
    final coupleId = _coupleId;
    if (userId == null || coupleId == null) return;

    final pending = await storage.hasPendingSync(userId);
    final localStatus = state.status;
    try {
      state = state.copyWith(isSyncing: true, clearError: true);
      if (pending && localStatus != null) {
        final synced = await repo.syncFullStatus(localStatus);
        await storage.saveMyStatus(synced, pendingSync: false);
        if (!mounted) return;
        state = state.copyWith(
          status: synced,
          isOffline: false,
          hasPendingSync: false,
          isSyncing: false,
        );
        return;
      }

      final remote = await repo.fetchMyStatus(userId);
      if (!mounted) return;
      if (remote != null) {
        await storage.saveMyStatus(remote, pendingSync: false);
        state = state.copyWith(
          status: remote,
          isOffline: false,
          hasPendingSync: false,
          isSyncing: false,
        );
      } else {
        state = state.copyWith(isOffline: false, isSyncing: false);
      }
    } catch (e, st) {
      _fail('status.sync', e, st);
      if (!mounted) return;
      state = state.copyWith(
        isOffline: true,
        isSyncing: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Updates Activity ONLY (Mood & Availability untouched).
  Future<void> updateActivity(ActivityId activity) async {
    final current = _ensureStatus();
    if (current == null) return;

    final expiresAt = ExpirationHelper.computeExpiresAt(activity);
    final optimistic = current.copyWith(
      activityId: activity,
      activityExpiresAt: expiresAt,
      clearExpiresAt: expiresAt == null,
      updatedAt: DateTime.now().toUtc(),
    );
    state = state.copyWith(status: optimistic, clearError: true);

    try {
      final saved = await repo.updateActivity(
        activity: activity,
        expiresAt: expiresAt,
      );
      await storage.saveMyStatus(saved, pendingSync: false);
      if (!mounted) return;
      state = state.copyWith(
        status: saved,
        isOffline: false,
        hasPendingSync: false,
      );
      if (onRemoteSynced != null) unawaited(onRemoteSynced!());
    } catch (e, st) {
      _fail('status.update_activity', e, st);
      await storage.saveMyStatus(optimistic, pendingSync: true);
      if (!mounted) return;
      state = state.copyWith(
        isOffline: true,
        hasPendingSync: true,
        errorMessage: e.toString(),
      );
    }
  }

  /// Updates Mood ONLY (Activity & Availability untouched).
  Future<void> updateMood(MoodId mood) async {
    final current = _ensureStatus();
    if (current == null) return;

    final optimistic = current.copyWith(
      moodId: mood,
      updatedAt: DateTime.now().toUtc(),
    );
    state = state.copyWith(status: optimistic, clearError: true);

    try {
      final saved = await repo.updateMood(mood);
      await storage.saveMyStatus(saved, pendingSync: false);
      if (!mounted) return;
      state = state.copyWith(
        status: saved,
        isOffline: false,
        hasPendingSync: false,
      );
      if (onRemoteSynced != null) unawaited(onRemoteSynced!());
    } catch (e, st) {
      _fail('status.update_mood', e, st);
      await storage.saveMyStatus(optimistic, pendingSync: true);
      if (!mounted) return;
      state = state.copyWith(
        isOffline: true,
        hasPendingSync: true,
        errorMessage: e.toString(),
      );
    }
  }

  /// Updates Availability ONLY (Activity & Mood untouched).
  Future<void> updateAvailability(AvailabilityId availability) async {
    final current = _ensureStatus();
    if (current == null) return;

    final optimistic = current.copyWith(
      availabilityId: availability,
      updatedAt: DateTime.now().toUtc(),
    );
    state = state.copyWith(status: optimistic, clearError: true);

    try {
      final saved = await repo.updateAvailability(availability);
      await storage.saveMyStatus(saved, pendingSync: false);
      if (!mounted) return;
      state = state.copyWith(
        status: saved,
        isOffline: false,
        hasPendingSync: false,
      );
      if (onRemoteSynced != null) unawaited(onRemoteSynced!());
    } catch (e, st) {
      _fail('status.update_availability', e, st);
      await storage.saveMyStatus(optimistic, pendingSync: true);
      if (!mounted) return;
      state = state.copyWith(
        isOffline: true,
        hasPendingSync: true,
        errorMessage: e.toString(),
      );
    }
  }

  /// Applies one of the 4 Quick Presets atomically.
  Future<void> applyPreset(QuickPresetId preset) async {
    final current = _ensureStatus();
    if (current == null) return;

    final expiresAt = ExpirationHelper.computeExpiresAt(preset.activity);
    final optimistic = current.copyWith(
      activityId: preset.activity,
      moodId: preset.mood,
      availabilityId: preset.availability,
      activityExpiresAt: expiresAt,
      clearExpiresAt: expiresAt == null,
      updatedAt: DateTime.now().toUtc(),
    );
    state = state.copyWith(status: optimistic, clearError: true);

    try {
      final saved = await repo.applyPreset(preset);
      await storage.saveMyStatus(saved, pendingSync: false);
      if (!mounted) return;
      state = state.copyWith(
        status: saved,
        isOffline: false,
        hasPendingSync: false,
      );
      if (onRemoteSynced != null) unawaited(onRemoteSynced!());
    } catch (e, st) {
      _fail('status.apply_preset', e, st);
      await storage.saveMyStatus(optimistic, pendingSync: true);
      if (!mounted) return;
      state = state.copyWith(
        isOffline: true,
        hasPendingSync: true,
        errorMessage: e.toString(),
      );
    }
  }

  UserStatus? _ensureStatus() {
    if (state.status != null) return state.status;
    if (_userId != null && _coupleId != null) {
      final created = UserStatus(userId: _userId, coupleId: _coupleId);
      state = state.copyWith(status: created);
      return created;
    }
    return null;
  }
}

/// Matches `CONTRACTS.md` section 5 (`userStatusProvider`).
final userStatusProvider =
    StateNotifierProvider<UserStatusNotifier, UserStatusState>((ref) {
  final user = ref.watch(authProvider);
  final couple = ref.watch(currentCoupleProvider).valueOrNull;
  return UserStatusNotifier(
    repo: ref.watch(statusRepositoryProvider),
    storage: ref.watch(localStatusStorageProvider),
    userId: user?.id,
    coupleId: couple?.id,
    onRemoteSynced: () =>
        ref.read(notificationsRepositoryProvider).dispatchPush('status'),
    errorReporter: (operation, error, stack) => ref.reportError(
      operation,
      error,
      stack: stack,
      source: DiagSource.repository,
      severity: DiagSeverity.warning,
    ),
  );
});
