import '../../core/constants/activity_ids.dart';
import '../../core/constants/availability_ids.dart';
import '../../core/constants/mood_ids.dart';
import '../../core/utils/expiration_helper.dart';

/// Model for `public.user_statuses` (3 independent dimensions).
class UserStatus {
  const UserStatus({
    required this.userId,
    required this.coupleId,
    this.activityId = ActivityId.relaxing,
    this.moodId = MoodId.normal,
    this.availabilityId = AvailabilityId.available,
    this.note,
    this.activityExpiresAt,
    this.updatedAt,
  });

  final String userId;
  final String coupleId;
  final ActivityId activityId;
  final MoodId moodId;
  final AvailabilityId availabilityId;
  final String? note;
  final DateTime? activityExpiresAt;
  final DateTime? updatedAt;

  ActivityId effectiveActivityAt([DateTime? now]) {
    return ExpirationHelper.resolveEffectiveActivity(
      activity: activityId,
      activityExpiresAt: activityExpiresAt,
      now: now,
    );
  }

  factory UserStatus.fromJson(Map<String, dynamic> json) {
    final rawExpires = json['activity_expires_at'] as String?;
    final rawUpdated = json['updated_at'] as String?;
    return UserStatus(
      userId: json['user_id'] as String,
      coupleId: json['couple_id'] as String,
      activityId: ActivityId.fromId((json['activity_id'] as String?) ?? 'relaxing'),
      moodId: MoodId.fromId((json['mood_id'] as String?) ?? 'normal'),
      availabilityId: AvailabilityId.fromId(
        (json['availability_id'] as String?) ?? 'available',
      ),
      note: json['note'] as String?,
      activityExpiresAt:
          rawExpires != null ? DateTime.tryParse(rawExpires)?.toUtc() : null,
      updatedAt:
          rawUpdated != null ? DateTime.tryParse(rawUpdated)?.toUtc() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'couple_id': coupleId,
      'activity_id': activityId.id,
      'mood_id': moodId.id,
      'availability_id': availabilityId.id,
      'note': note,
      'activity_expires_at': activityExpiresAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
    };
  }

  UserStatus copyWith({
    ActivityId? activityId,
    MoodId? moodId,
    AvailabilityId? availabilityId,
    String? note,
    bool clearNote = false,
    DateTime? activityExpiresAt,
    bool clearExpiresAt = false,
    DateTime? updatedAt,
  }) {
    return UserStatus(
      userId: userId,
      coupleId: coupleId,
      activityId: activityId ?? this.activityId,
      moodId: moodId ?? this.moodId,
      availabilityId: availabilityId ?? this.availabilityId,
      note: clearNote ? null : (note ?? this.note),
      activityExpiresAt: clearExpiresAt
          ? null
          : (activityExpiresAt ?? this.activityExpiresAt),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
