/// Model for `public.couples`.
class Couple {
  const Couple({
    required this.id,
    required this.memberOne,
    this.memberTwo,
    this.inviteCode,
    this.inviteExpiresAt,
    this.welcomeMessage,
    this.memberTwoWelcomeSeenAt,
    this.createdAt,
  });

  final String id;
  final String memberOne;
  final String? memberTwo;
  final String? inviteCode;
  final DateTime? inviteExpiresAt;
  final String? welcomeMessage;
  final DateTime? memberTwoWelcomeSeenAt;
  final DateTime? createdAt;

  bool get isPaired => memberTwo != null && memberTwo!.isNotEmpty;

  String? partnerIdFor(String myUserId) {
    if (myUserId == memberOne) return memberTwo;
    if (myUserId == memberTwo) return memberOne;
    return null;
  }

  factory Couple.fromJson(Map<String, dynamic> json) {
    final rawExpires = json['invite_expires_at'] as String?;
    final rawSeen = json['member_two_welcome_seen_at'] as String?;
    final rawCreated = json['created_at'] as String?;
    return Couple(
      id: json['id'] as String,
      memberOne: json['member_one'] as String,
      memberTwo: json['member_two'] as String?,
      inviteCode: json['invite_code'] as String?,
      inviteExpiresAt: rawExpires != null ? DateTime.tryParse(rawExpires) : null,
      welcomeMessage: json['welcome_message'] as String?,
      memberTwoWelcomeSeenAt: rawSeen != null ? DateTime.tryParse(rawSeen) : null,
      createdAt: rawCreated != null ? DateTime.tryParse(rawCreated) : null,
    );
  }
}
