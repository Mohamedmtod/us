/// Model for `public.notification_preferences`.
class NotificationPreferences {
  const NotificationPreferences({
    required this.userId,
    this.notesEnabled = true,
    this.interactionsEnabled = true,
    this.statusNotificationsEnabled = false,
    this.updatedAt,
  });

  final String userId;
  final bool notesEnabled;
  final bool interactionsEnabled;
  final bool statusNotificationsEnabled;
  final DateTime? updatedAt;

  factory NotificationPreferences.defaultsFor(String userId) {
    return NotificationPreferences(
      userId: userId,
      notesEnabled: true,
      interactionsEnabled: true,
      statusNotificationsEnabled: false,
    );
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    final rawUpdatedAt = json['updated_at'] as String?;
    return NotificationPreferences(
      userId: json['user_id'] as String,
      notesEnabled: (json['notes_enabled'] as bool?) ?? true,
      interactionsEnabled: (json['interactions_enabled'] as bool?) ?? true,
      statusNotificationsEnabled:
          (json['status_notifications_enabled'] as bool?) ?? false,
      updatedAt:
          rawUpdatedAt != null ? DateTime.tryParse(rawUpdatedAt)?.toUtc() : null,
    );
  }

  Map<String, dynamic> toUpsertJson() {
    return {
      'user_id': userId,
      'notes_enabled': notesEnabled,
      'interactions_enabled': interactionsEnabled,
      'status_notifications_enabled': statusNotificationsEnabled,
    };
  }

  NotificationPreferences copyWith({
    bool? notesEnabled,
    bool? interactionsEnabled,
    bool? statusNotificationsEnabled,
  }) {
    return NotificationPreferences(
      userId: userId,
      notesEnabled: notesEnabled ?? this.notesEnabled,
      interactionsEnabled: interactionsEnabled ?? this.interactionsEnabled,
      statusNotificationsEnabled:
          statusNotificationsEnabled ?? this.statusNotificationsEnabled,
      updatedAt: updatedAt,
    );
  }
}
