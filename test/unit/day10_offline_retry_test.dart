import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/data/datasources/local_storage.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/providers/user_status_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/screen_harness.dart';

/// Repository whose network can be switched off to simulate offline.
class _FlakyRepo extends StubStatusRepo {
  bool offline = false;
  int syncCalls = 0;

  void _check() {
    if (offline) throw Exception('SocketException: offline');
  }

  @override
  Future<UserStatus?> fetchMyStatus(String userId) async {
    _check();
    return super.fetchMyStatus(userId);
  }

  @override
  Future<UserStatus> updateMood(MoodId mood) async {
    _check();
    return super.updateMood(mood);
  }

  @override
  Future<UserStatus> syncFullStatus(UserStatus s) async {
    syncCalls++;
    _check();
    status = s;
    return s;
  }
}

Future<void> _until(bool Function() cond, {int maxMs = 3000}) async {
  final end = DateTime.now().add(Duration(milliseconds: maxMs));
  while (!cond() && DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  UserStatusNotifier make(_FlakyRepo repo) => UserStatusNotifier(
        repo: repo,
        storage: LocalStatusStorage(),
        userId: 'u1',
        coupleId: 'c1',
        retryInterval: const Duration(milliseconds: 80),
      );

  test('offline change is retried automatically and synced exactly once',
      () async {
    SharedPreferences.setMockInitialValues({});
    final repo = _FlakyRepo();
    final notifier = make(repo);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    repo.offline = true;
    await notifier.updateMood(MoodId.happy);
    expect(notifier.state.isOffline, isTrue);
    expect(notifier.state.hasPendingSync, isTrue);

    // Still offline: retries keep failing, state stays pending (no crash).
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(notifier.state.hasPendingSync, isTrue);
    final failedAttempts = repo.syncCalls;
    expect(failedAttempts, greaterThan(0), reason: 'retry timer fired');

    // Network returns: the next retry flushes without any user action.
    repo.offline = false;
    await _until(() => !notifier.state.hasPendingSync);
    expect(notifier.state.hasPendingSync, isFalse);
    expect(notifier.state.isOffline, isFalse);
    expect(repo.status.moodId, MoodId.happy);

    // Once synced the timer stops: no further sync attempts.
    final callsAfterSync = repo.syncCalls;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(repo.syncCalls, callsAfterSync, reason: 'retry timer stopped');
    notifier.dispose();
  });

  test('disposing while pending cancels the retry timer', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = _FlakyRepo();
    final notifier = make(repo);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    repo.offline = true;
    await notifier.updateMood(MoodId.sad);
    expect(notifier.state.hasPendingSync, isTrue);

    notifier.dispose();
    final calls = repo.syncCalls;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(repo.syncCalls, calls);
  });
}
