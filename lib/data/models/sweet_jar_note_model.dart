import '../../core/constants/sweet_jar_categories.dart';

/// Model for `public.sweet_jar_notes`.
class SweetJarNote {
  const SweetJarNote({
    required this.id,
    required this.coupleId,
    required this.authorId,
    required this.category,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  static const int maxChars = 200;

  final String id;
  final String coupleId;
  final String authorId;
  final SweetJarCategory category;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory SweetJarNote.fromJson(Map<String, dynamic> json) {
    return SweetJarNote(
      id: json['id'] as String,
      coupleId: json['couple_id'] as String,
      authorId: json['author_id'] as String,
      category: SweetJarCategory.fromId(
        (json['category'] as String?) ?? 'general',
      ),
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
      updatedAt: DateTime.parse(
        (json['updated_at'] as String?) ?? (json['created_at'] as String),
      ).toUtc(),
    );
  }
}
