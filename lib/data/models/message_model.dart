/// Model for `public.messages` (Little Notes, max 200 chars).
class LittleNote {
  const LittleNote({
    required this.id,
    required this.coupleId,
    required this.senderId,
    required this.content,
    required this.createdAt,
  });

  static const int maxChars = 200;

  final String id;
  final String coupleId;
  final String senderId;
  final String content;
  final DateTime createdAt;

  factory LittleNote.fromJson(Map<String, dynamic> json) {
    return LittleNote(
      id: json['id'] as String,
      coupleId: json['couple_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
    );
  }
}
