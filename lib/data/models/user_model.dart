/// Character type locked to `'boy'` or `'girl'` per `docs/CONTRACTS.md`.
enum AvatarType {
  boy('boy'),
  girl('girl');

  const AvatarType(this.id);
  final String id;

  static AvatarType fromId(String value) {
    return AvatarType.values.firstWhere(
      (item) => item.id == value,
      orElse: () => AvatarType.boy,
    );
  }
}

/// Model for `public.profiles`.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.avatarType,
    this.birthDate,
    this.hideActivity = false,
    this.reduceMotion = false,
    this.createdAt,
  });

  final String id;
  final String displayName;
  final AvatarType avatarType;
  final DateTime? birthDate;
  final bool hideActivity;
  final bool reduceMotion;
  final DateTime? createdAt;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawBirthDate = json['birth_date'] as String?;
    final rawCreatedAt = json['created_at'] as String?;
    return UserProfile(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      avatarType: AvatarType.fromId(json['avatar_type'] as String),
      birthDate: rawBirthDate != null ? DateTime.tryParse(rawBirthDate) : null,
      hideActivity: (json['hide_activity'] as bool?) ?? false,
      reduceMotion: (json['reduce_motion'] as bool?) ?? false,
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }

  Map<String, dynamic> toUpsertJson() {
    return {
      'id': id,
      'display_name': displayName.trim(),
      'avatar_type': avatarType.id,
      'birth_date': birthDate?.toIso8601String().split('T').first,
      'hide_activity': hideActivity,
      'reduce_motion': reduceMotion,
    };
  }

  UserProfile copyWith({
    String? displayName,
    AvatarType? avatarType,
    DateTime? birthDate,
    bool clearBirthDate = false,
    bool? hideActivity,
    bool? reduceMotion,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      avatarType: avatarType ?? this.avatarType,
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
      hideActivity: hideActivity ?? this.hideActivity,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      createdAt: createdAt,
    );
  }
}
