import '../constants/activity_ids.dart';
import '../constants/availability_ids.dart';
import '../constants/mood_ids.dart';

/// Shared computed / lazy expiration logic used by app and widgets.
class ExpirationHelper {
  ExpirationHelper._();

  static DateTime? computeExpiresAt(
    ActivityId activity, {
    DateTime? now,
  }) {
    final expiry = activity.defaultExpiry;
    if (expiry == null) return null;
    final base = (now ?? DateTime.now()).toUtc();
    return base.add(expiry);
  }

  /// Evaluates `effective_activity` locally (works offline).
  /// Preserves mood and availability untouched.
  static ActivityId resolveEffectiveActivity({
    required ActivityId activity,
    required DateTime? activityExpiresAt,
    DateTime? now,
  }) {
    if (activityExpiresAt == null) return activity;
    final current = (now ?? DateTime.now()).toUtc();
    if (current.isAfter(activityExpiresAt.toUtc())) {
      return ActivityId.relaxing;
    }
    return activity;
  }
}

/// Maps frozen enum IDs to localized labels cleanly.
class StatusLabelHelper {
  StatusLabelHelper._();

  static String activityLabel(
    ActivityId activity, {
    required String studying,
    required String atWork,
    required String working,
    String coding = '',
    String homework = '',
    required String onBreak,
    required String sleeping,
    required String relaxing,
  }) {
    switch (activity) {
      case ActivityId.studying:
        return studying;
      case ActivityId.atWork:
        return atWork;
      case ActivityId.working:
        return working;
      case ActivityId.coding:
        return coding;
      case ActivityId.homework:
        return homework;
      case ActivityId.onBreak:
        return onBreak;
      case ActivityId.sleeping:
        return sleeping;
      case ActivityId.relaxing:
        return relaxing;
    }
  }

  static String moodLabel(
    MoodId mood, {
    required String normal,
    required String happy,
    required String calm,
    required String sad,
    required String upset,
    required String missingYou,
  }) {
    switch (mood) {
      case MoodId.normal:
        return normal;
      case MoodId.happy:
        return happy;
      case MoodId.calm:
        return calm;
      case MoodId.sad:
        return sad;
      case MoodId.upset:
        return upset;
      case MoodId.missingYou:
        return missingYou;
    }
  }

  static String availabilityLabel(
    AvailabilityId availability, {
    required String available,
    String canCall = '',
    required String replyLater,
    required String doNotDisturb,
  }) {
    switch (availability) {
      case AvailabilityId.available:
        return available;
      case AvailabilityId.canCall:
        return canCall;
      case AvailabilityId.replyLater:
        return replyLater;
      case AvailabilityId.doNotDisturb:
        return doNotDisturb;
    }
  }
}
