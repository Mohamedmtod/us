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

/// Independent recolorable garment slots per avatar (ADR-ENV-19).
enum GarmentPiece {
  boyHoodie('hoodie'),
  boyPants('pants'),
  girlHijab('hijab'),
  girlTop('top'),
  girlSkirt('skirt');

  const GarmentPiece(this.id);
  final String id;

  static List<GarmentPiece> forAvatar(AvatarType avatar) =>
      avatar == AvatarType.boy
          ? const [GarmentPiece.boyHoodie, GarmentPiece.boyPants]
          : const [
              GarmentPiece.girlHijab,
              GarmentPiece.girlTop,
              GarmentPiece.girlSkirt,
            ];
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
    this.outfitColorHex,
    this.outfitSecondaryHex,
    this.outfitTertiaryHex,
    this.createdAt,
  });

  final String id;
  final String displayName;
  final AvatarType avatarType;
  final DateTime? birthDate;
  final bool hideActivity;
  final bool reduceMotion;

  /// Boy: hoodie; Girl: hijab (`^#[0-9A-Fa-f]{6}$` or null = default-v1).
  final String? outfitColorHex;

  /// Boy: pants; Girl: top/sweater (`^#[0-9A-Fa-f]{6}$` or null = default-v1).
  final String? outfitSecondaryHex;

  /// Girl: skirt (`^#[0-9A-Fa-f]{6}$` or null = default-v1).
  final String? outfitTertiaryHex;

  final DateTime? createdAt;

  String? colorForPiece(GarmentPiece piece) {
    switch (piece) {
      case GarmentPiece.boyHoodie:
      case GarmentPiece.girlHijab:
        return outfitColorHex;
      case GarmentPiece.boyPants:
      case GarmentPiece.girlTop:
        return outfitSecondaryHex;
      case GarmentPiece.girlSkirt:
        return outfitTertiaryHex;
    }
  }

  UserProfile withPieceColor(GarmentPiece piece, String? hex) {
    switch (piece) {
      case GarmentPiece.boyHoodie:
      case GarmentPiece.girlHijab:
        return copyWith(
          outfitColorHex: hex,
          clearOutfitColor: hex == null,
        );
      case GarmentPiece.boyPants:
      case GarmentPiece.girlTop:
        return copyWith(
          outfitSecondaryHex: hex,
          clearOutfitSecondary: hex == null,
        );
      case GarmentPiece.girlSkirt:
        return copyWith(
          outfitTertiaryHex: hex,
          clearOutfitTertiary: hex == null,
        );
    }
  }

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
      outfitColorHex: normalizeHexColor(json['outfit_color_hex'] as String?),
      outfitSecondaryHex:
          normalizeHexColor(json['outfit_secondary_hex'] as String?),
      outfitTertiaryHex:
          normalizeHexColor(json['outfit_tertiary_hex'] as String?),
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
      'outfit_color_hex': normalizeHexColor(outfitColorHex),
      'outfit_secondary_hex': normalizeHexColor(outfitSecondaryHex),
      'outfit_tertiary_hex': normalizeHexColor(outfitTertiaryHex),
    };
  }

  UserProfile copyWith({
    String? displayName,
    AvatarType? avatarType,
    DateTime? birthDate,
    bool clearBirthDate = false,
    bool? hideActivity,
    bool? reduceMotion,
    String? outfitColorHex,
    bool clearOutfitColor = false,
    String? outfitSecondaryHex,
    bool clearOutfitSecondary = false,
    String? outfitTertiaryHex,
    bool clearOutfitTertiary = false,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      avatarType: avatarType ?? this.avatarType,
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
      hideActivity: hideActivity ?? this.hideActivity,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      outfitColorHex:
          clearOutfitColor ? null : (outfitColorHex ?? this.outfitColorHex),
      outfitSecondaryHex: clearOutfitSecondary
          ? null
          : (outfitSecondaryHex ?? this.outfitSecondaryHex),
      outfitTertiaryHex: clearOutfitTertiary
          ? null
          : (outfitTertiaryHex ?? this.outfitTertiaryHex),
      createdAt: createdAt,
    );
  }
}

final RegExp _hexPattern = RegExp(r'^#?[0-9A-Fa-f]{6}$');

/// Normalizes a `#RRGGBB` or `RRGGBB` string to uppercase `#RRGGBB`, or `null`.
String? normalizeHexColor(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (!_hexPattern.hasMatch(trimmed)) return null;
  final hex = trimmed.startsWith('#') ? trimmed.substring(1) : trimmed;
  return '#${hex.toUpperCase()}';
}
