/// Warm, non-surveillance relative timestamp helper (PRD Emotional UX Rule #3).
class TimestampFormatter {
  TimestampFormatter._();

  static const Duration staleThreshold = Duration(hours: 6);

  static bool isStale(DateTime? updatedAt, {DateTime? now}) {
    if (updatedAt == null) return false;
    final current = (now ?? DateTime.now()).toUtc();
    return current.difference(updatedAt.toUtc()) > staleThreshold;
  }

  /// Age of user content (notes, gestures, jar notes): minutes, then hours,
  /// then days. Unlike [formatRelative] it never collapses into the
  /// "updated a while ago" status wording.
  static String formatAge({
    required DateTime? createdAt,
    required String nowLabel,
    required String Function(int minutes) minutesAgo,
    required String Function(int hours) hoursAgo,
    required String Function(int days) daysAgo,
    DateTime? now,
  }) {
    if (createdAt == null) return nowLabel;
    final current = (now ?? DateTime.now()).toUtc();
    final diff = current.difference(createdAt.toUtc());
    if (diff.isNegative || diff.inMinutes < 1) return nowLabel;
    if (diff.inMinutes < 60) return minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return hoursAgo(diff.inHours);
    return daysAgo(diff.inDays);
  }

  static String formatRelative({
    required DateTime? updatedAt,
    required String nowLabel,
    required String Function(int minutes) minutesAgo,
    required String Function(int hours) hoursAgo,
    required String staleLabel,
    DateTime? now,
  }) {
    if (updatedAt == null) return nowLabel;
    final current = (now ?? DateTime.now()).toUtc();
    final diff = current.difference(updatedAt.toUtc());

    if (diff.isNegative || diff.inMinutes < 1) {
      return nowLabel;
    }
    if (diff.inMinutes < 60) {
      return minutesAgo(diff.inMinutes);
    }
    if (diff <= staleThreshold) {
      return hoursAgo(diff.inHours);
    }
    return staleLabel;
  }
}
