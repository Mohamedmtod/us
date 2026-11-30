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
  });

  final String id;
  final String coupleId;
  final String senderId;
  final String receiverId;
  final InteractionType interactionType;
  final DateTime createdAt;
  final DateTime? viewedAt;

  bool get isTakeoverType =>
      interactionType == InteractionType.hug ||
      interactionType == InteractionType.kiss ||
      interactionType == InteractionType.cheerUp;

  factory CoupleInteraction.fromJson(Map<String, dynamic> json) {
    final rawViewed = json['viewed_at'] as String?;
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
    );
  }
}
