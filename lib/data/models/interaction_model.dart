import '../../core/constants/interaction_types.dart';

/// Model for `public.interactions`.
class CoupleInteraction {
  const CoupleInteraction({
    required this.id,
    required this.coupleId,
    required this.senderId,
    required this.receiverId,
    required this.interactionType,
    required this.createdAt,
    this.viewedAt,
    this.status = InteractionRequestStatus.sent,
    this.respondedAt,
    this.variant,
  });

  final String id;
  final String coupleId;
  final String senderId;
  final String receiverId;
  final InteractionType interactionType;
  final DateTime createdAt;
  final DateTime? viewedAt;
  final InteractionRequestStatus status;
  final DateTime? respondedAt;
  final KissVariant? variant;

  bool get isTakeoverType =>
      interactionType == InteractionType.hug ||
      interactionType == InteractionType.kiss ||
      interactionType == InteractionType.cheerUp;

  CoupleInteraction copyWith({
    String? id,
    String? coupleId,
    String? senderId,
    String? receiverId,
    InteractionType? interactionType,
    DateTime? createdAt,
    DateTime? viewedAt,
    InteractionRequestStatus? status,
    DateTime? respondedAt,
    KissVariant? variant,
  }) {
    return CoupleInteraction(
      id: id ?? this.id,
      coupleId: coupleId ?? this.coupleId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      interactionType: interactionType ?? this.interactionType,
      createdAt: createdAt ?? this.createdAt,
      viewedAt: viewedAt ?? this.viewedAt,
      status: status ?? this.status,
      respondedAt: respondedAt ?? this.respondedAt,
      variant: variant ?? this.variant,
    );
  }

  factory CoupleInteraction.fromJson(Map<String, dynamic> json) {
    final rawViewed = json['viewed_at'] as String?;
    final rawResponded = json['responded_at'] as String?;
    return CoupleInteraction(
      id: json['id'] as String,
      coupleId: json['couple_id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      interactionType: InteractionType.fromId(
        json['interaction_type'] as String,
      ),
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
      viewedAt:
          rawViewed != null ? DateTime.tryParse(rawViewed)?.toUtc() : null,
      status: InteractionRequestStatus.fromId(json['status'] as String?),
      respondedAt: rawResponded != null
          ? DateTime.tryParse(rawResponded)?.toUtc()
          : null,
      variant: KissVariant.fromId(json['variant'] as String?),
    );
  }
}
