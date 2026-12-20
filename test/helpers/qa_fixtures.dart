import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/constants/sweet_jar_categories.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/models/sweet_jar_note_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Controllable UTC clock for deterministic expiration, TTL & staleness tests.
class FakeClock {
  FakeClock([DateTime? initial])
      : _now = (initial ?? DateTime.utc(2026, 12, 20, 12, 0)).toUtc();

  DateTime _now;

  DateTime call() => _now;

  DateTime get now => _now;

  void advance(Duration delta) {
    _now = _now.add(delta);
  }

  void set(DateTime value) {
    _now = value.toUtc();
  }
}

/// Shared deterministic QA fixtures for unit, widget, and integration tests.
class QaFixtures {
  QaFixtures._();

  static const String coupleId = '00000000-0000-4000-8000-00000000c001';
  static const String boyId = '00000000-0000-4000-8000-00000000b001';
  static const String girlId = '00000000-0000-4000-8000-00000000a001';
  static const String intruderId = '00000000-0000-4000-8000-00000000e001';

  static UserProfile boyProfile({String? id, String displayName = 'Mohamed'}) =>
      UserProfile(
        id: id ?? boyId,
        displayName: displayName,
        avatarType: AvatarType.boy,
        createdAt: DateTime.utc(2026, 12, 1),
      );

  static UserProfile girlProfile({String? id, String displayName = 'Tasbeeh'}) =>
      UserProfile(
        id: id ?? girlId,
        displayName: displayName,
        avatarType: AvatarType.girl,
        createdAt: DateTime.utc(2026, 12, 1),
      );

  static UserProfile intruderProfile() => UserProfile(
        id: intruderId,
        displayName: 'Intruder',
        avatarType: AvatarType.boy,
        createdAt: DateTime.utc(2026, 12, 1),
      );

  static Couple activeCouple({
    String id = coupleId,
    String memberOne = boyId,
    String memberTwo = girlId,
    String inviteCode = 'AB23CD45',
  }) =>
      Couple(
        id: id,
        memberOne: memberOne,
        memberTwo: memberTwo,
        inviteCode: inviteCode,
        welcomeMessage: 'Welcome to our space',
        createdAt: DateTime.utc(2026, 12, 1),
      );

  static UserStatus sampleStatus({
    String userId = boyId,
    String coupleId = QaFixtures.coupleId,
    ActivityId activity = ActivityId.studying,
    MoodId mood = MoodId.happy,
    AvailabilityId availability = AvailabilityId.available,
    DateTime? expiresAt,
    DateTime? updatedAt,
  }) =>
      UserStatus(
        userId: userId,
        coupleId: coupleId,
        activityId: activity,
        moodId: mood,
        availabilityId: availability,
        activityExpiresAt: expiresAt,
        updatedAt: updatedAt ?? DateTime.utc(2026, 12, 20, 11, 55),
      );

  static LittleNote sampleMessage({
    String id = 'msg-1',
    String coupleId = QaFixtures.coupleId,
    String senderId = boyId,
    String content = 'وحشتيني النهاردة',
    DateTime? createdAt,
  }) =>
      LittleNote(
        id: id,
        coupleId: coupleId,
        senderId: senderId,
        content: content,
        createdAt: createdAt ?? DateTime.utc(2026, 12, 20, 11, 50),
      );

  static SweetJarNote sampleSweetJarNote({
    String id = 'jar-1',
    String coupleId = QaFixtures.coupleId,
    String authorId = boyId,
    SweetJarCategory category = SweetJarCategory.general,
    String content = 'أنتِ أحلى حاجة في يومي',
    DateTime? createdAt,
  }) {
    final ts = createdAt ?? DateTime.utc(2026, 12, 20, 10, 0);
    return SweetJarNote(
      id: id,
      coupleId: coupleId,
      authorId: authorId,
      category: category,
      content: content,
      createdAt: ts,
      updatedAt: ts,
    );
  }

  static CoupleInteraction sampleInteraction({
    String id = 'int-1',
    String coupleId = QaFixtures.coupleId,
    String senderId = boyId,
    String receiverId = girlId,
    InteractionType type = InteractionType.hug,
    InteractionRequestStatus status = InteractionRequestStatus.sent,
    KissVariant? variant,
    DateTime? createdAt,
    DateTime? viewedAt,
    DateTime? respondedAt,
  }) =>
      CoupleInteraction(
        id: id,
        coupleId: coupleId,
        senderId: senderId,
        receiverId: receiverId,
        interactionType: type,
        status: status,
        variant: variant,
        createdAt: createdAt ?? DateTime.utc(2026, 12, 20, 11, 58),
        viewedAt: viewedAt,
        respondedAt: respondedAt,
      );
}

/// Asserts that user-visible text never leaks raw backend/stack jargon.
void expectNoRawBackendLeak(String rendered) {
  final forbidden = RegExp(
    r'PostgrestException|SocketException|FormatException|ClientException|'
    r'StackTrace|duplicate key|violates row-level security|'
    r'violates check constraint|new row for relation',
    caseSensitive: false,
  );
  expect(
    forbidden.hasMatch(rendered),
    isFalse,
    reason: 'Leaked raw backend message in UI text: "$rendered"',
  );
}

/// Asserts that sanitized diagnostics output omits all [forbidden] substrings.
void expectSanitized(String output, {List<String> forbidden = const []}) {
  for (final secret in forbidden) {
    expect(
      output.contains(secret),
      isFalse,
      reason: 'Sanitized output leaked forbidden value: "$secret"',
    );
  }
}

/// LIFO async cleanup runner that prevents silent orphan accounts in live tests.
class QaCleanupRegistry {
  final List<(String label, Future<void> Function() action)> _actions = [];

  void register(String label, Future<void> Function() action) {
    _actions.add((label, action));
  }

  /// Runs every cleanup callback in reverse order even if earlier ones fail.
  /// Throws a [StateError] summarizing any failures so orphan leaks never hide.
  Future<void> runAll() async {
    final errors = <String>[];
    for (final (label, action) in _actions.reversed) {
      try {
        await action();
      } catch (e) {
        errors.add('$label: $e');
      }
    }
    _actions.clear();
    if (errors.isNotEmpty) {
      throw StateError(
        'QA cleanup failed for ${errors.length} resource(s):\n'
        '${errors.join('\n')}',
      );
    }
  }
}
