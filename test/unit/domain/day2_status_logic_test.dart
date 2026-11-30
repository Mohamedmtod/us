import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/constants/quick_presets.dart';
import 'package:between_us/core/utils/expiration_helper.dart';
import 'package:between_us/core/utils/timestamp_formatter.dart';
import 'package:between_us/data/datasources/local_storage.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/repositories/status_repository.dart';
import 'package:between_us/providers/user_status_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeStatusRepository implements StatusRepository {
  bool failNext = false;
  UserStatus serverStatus = UserStatus(
    userId: 'u1',
    coupleId: 'c1',
    activityId: ActivityId.relaxing,
    moodId: MoodId.normal,
    availabilityId: AvailabilityId.available,
  );

  @override
  Future<UserStatus?> fetchMyStatus(String userId) async {
    if (failNext) throw Exception('offline');
    return serverStatus;
  }

  @override
  Future<UserStatus?> fetchPartnerStatus() async => null;

  @override
  Future<UserStatus> updateActivity({
    required ActivityId activity,
    DateTime? expiresAt,
  }) async {
    if (failNext) throw Exception('offline');
    serverStatus = serverStatus.copyWith(
      activityId: activity,
      activityExpiresAt: expiresAt,
      clearExpiresAt: expiresAt == null,
      updatedAt: DateTime.now().toUtc(),
    );
    return serverStatus;
  }

  @override
  Future<UserStatus> updateMood(MoodId mood) async {
    if (failNext) throw Exception('offline');
    serverStatus = serverStatus.copyWith(
      moodId: mood,
      updatedAt: DateTime.now().toUtc(),
    );
    return serverStatus;
  }

  @override
  Future<UserStatus> updateAvailability(AvailabilityId availability) async {
    if (failNext) throw Exception('offline');
    serverStatus = serverStatus.copyWith(
      availabilityId: availability,
      updatedAt: DateTime.now().toUtc(),
    );
    return serverStatus;
  }

  @override
  Future<UserStatus> applyPreset(QuickPresetId preset) async {
    if (failNext) throw Exception('offline');
    final exp = ExpirationHelper.computeExpiresAt(preset.activity);
    serverStatus = serverStatus.copyWith(
      activityId: preset.activity,
      moodId: preset.mood,
      availabilityId: preset.availability,
      activityExpiresAt: exp,
      clearExpiresAt: exp == null,
      updatedAt: DateTime.now().toUtc(),
    );
    return serverStatus;
  }

  @override
  Future<UserStatus> syncFullStatus(UserStatus status) async {
    if (failNext) throw Exception('offline');
    serverStatus = status.copyWith(updatedAt: DateTime.now().toUtc());
    return serverStatus;
  }

  @override
  RealtimeChannel subscribeToPartnerChanges({
    required String coupleId,
    String? partnerUserId,
    required void Function() onStatusChanged,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> unsubscribeChannel(RealtimeChannel channel) async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Computed Lazy Expiration', () {
    test('computes locked default durations per activity', () {
      final base = DateTime.utc(2026, 11, 30, 10, 0);
      expect(
        ExpirationHelper.computeExpiresAt(ActivityId.studying, now: base),
        base.add(const Duration(hours: 2)),
      );
      expect(
        ExpirationHelper.computeExpiresAt(ActivityId.atWork, now: base),
        base.add(const Duration(hours: 4)),
      );
      expect(
        ExpirationHelper.computeExpiresAt(ActivityId.working, now: base),
        base.add(const Duration(hours: 2)),
      );
      expect(
        ExpirationHelper.computeExpiresAt(ActivityId.onBreak, now: base),
        base.add(const Duration(minutes: 30)),
      );
      expect(
        ExpirationHelper.computeExpiresAt(ActivityId.sleeping, now: base),
        base.add(const Duration(hours: 8)),
      );
      expect(
        ExpirationHelper.computeExpiresAt(ActivityId.relaxing, now: base),
        isNull,
      );
    });

    test('falls back to relaxing after expiry while preserving mood & availability', () {
      final expiresAt = DateTime.utc(2026, 11, 30, 12, 0);
      final status = UserStatus(
        userId: 'u1',
        coupleId: 'c1',
        activityId: ActivityId.studying,
        moodId: MoodId.missingYou,
        availabilityId: AvailabilityId.replyLater,
        activityExpiresAt: expiresAt,
      );

      expect(
        status.effectiveActivityAt(DateTime.utc(2026, 11, 30, 11, 30)),
        ActivityId.studying,
      );
      expect(
        status.effectiveActivityAt(DateTime.utc(2026, 11, 30, 12, 1)),
        ActivityId.relaxing,
      );
      expect(status.moodId, MoodId.missingYou);
      expect(status.availabilityId, AvailabilityId.replyLater);
    });
  });

  group('Warm TimestampFormatter', () {
    test('formats now, minutes, hours, and >6h stale indicator', () {
      final now = DateTime.utc(2026, 11, 30, 15, 0);
      expect(
        TimestampFormatter.formatRelative(
          updatedAt: DateTime.utc(2026, 11, 30, 14, 59, 40),
          nowLabel: 'now',
          minutesAgo: (m) => '${m}m',
          hoursAgo: (h) => '${h}h',
          staleLabel: 'stale',
          now: now,
        ),
        'now',
      );
      expect(
        TimestampFormatter.formatRelative(
          updatedAt: DateTime.utc(2026, 11, 30, 14, 45),
          nowLabel: 'now',
          minutesAgo: (m) => '${m}m',
          hoursAgo: (h) => '${h}h',
          staleLabel: 'stale',
          now: now,
        ),
        '15m',
      );
      expect(
        TimestampFormatter.formatRelative(
          updatedAt: DateTime.utc(2026, 11, 30, 12, 0),
          nowLabel: 'now',
          minutesAgo: (m) => '${m}m',
          hoursAgo: (h) => '${h}h',
          staleLabel: 'stale',
          now: now,
        ),
        '3h',
      );
      expect(
        TimestampFormatter.isStale(
          DateTime.utc(2026, 11, 30, 8, 0),
          now: now,
        ),
        isTrue,
      );
    });
  });

  group('UserStatusNotifier independence, presets & offline recovery', () {
    test('updating one dimension never overwrites the other two', () async {
      final repo = _FakeStatusRepository();
      final notifier = UserStatusNotifier(
        repo: repo,
        storage: LocalStatusStorage(),
        userId: 'u1',
        coupleId: 'c1',
      );
      await Future<void>.delayed(Duration.zero);

      await notifier.updateActivity(ActivityId.studying);
      await notifier.updateMood(MoodId.missingYou);
      await notifier.updateAvailability(AvailabilityId.replyLater);
      await notifier.updateActivity(ActivityId.onBreak);

      final s = notifier.state.status!;
      expect(s.activityId, ActivityId.onBreak);
      expect(s.moodId, MoodId.missingYou);
      expect(s.availabilityId, AvailabilityId.replyLater);
    });

    test('QuickPreset atWork sets all 3 dimensions cleanly', () async {
      final repo = _FakeStatusRepository();
      final notifier = UserStatusNotifier(
        repo: repo,
        storage: LocalStatusStorage(),
        userId: 'u1',
        coupleId: 'c1',
      );
      await Future<void>.delayed(Duration.zero);

      await notifier.applyPreset(QuickPresetId.atWork);
      final s = notifier.state.status!;
      expect(s.activityId, ActivityId.atWork);
      expect(s.moodId, MoodId.normal);
      expect(s.availabilityId, AvailabilityId.replyLater);
      expect(s.activityExpiresAt, isNotNull);
    });

    test('offline mutation caches locally and flushes on reconnect', () async {
      final repo = _FakeStatusRepository();
      final storage = LocalStatusStorage();
      final notifier = UserStatusNotifier(
        repo: repo,
        storage: storage,
        userId: 'u1',
        coupleId: 'c1',
      );
      await Future<void>.delayed(Duration.zero);

      repo.failNext = true;
      await notifier.updateMood(MoodId.happy);

      expect(notifier.state.isOffline, isTrue);
      expect(notifier.state.hasPendingSync, isTrue);
      expect(notifier.state.status?.moodId, MoodId.happy);

      repo.failNext = false;
      await notifier.syncFromServerOrFlushPending();

      expect(notifier.state.isOffline, isFalse);
      expect(notifier.state.hasPendingSync, isFalse);
      expect(repo.serverStatus.moodId, MoodId.happy);
    });
  });
}
