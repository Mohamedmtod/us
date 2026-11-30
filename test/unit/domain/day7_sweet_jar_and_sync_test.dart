import 'dart:math' as math;

import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/constants/sweet_jar_categories.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/models/sweet_jar_note_model.dart';
import 'package:between_us/data/repositories/sweet_jar_repository.dart';
import 'package:between_us/shared/animations/sync_magic_connector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SweetJarCategory & SweetJarNote', () {
    test('maps all 5 frozen categories and defaults unknown to general', () {
      expect(
        SweetJarCategory.values.map((e) => e.id).toList(),
        ['general', 'miss_me', 'sad', 'studying', 'morning'],
      );
      expect(SweetJarCategory.fromId('miss_me'), SweetJarCategory.missMe);
      expect(SweetJarCategory.fromId('unknown_cat'), SweetJarCategory.general);
    });

    test('parses JSON cleanly and locks maxChars at 200', () {
      expect(SweetJarNote.maxChars, 200);
      final note = SweetJarNote.fromJson({
        'id': 'n1',
        'couple_id': 'c1',
        'author_id': 'u1',
        'category': 'studying',
        'content': 'ربنا يوفقك في المذاكرة 🤍',
        'created_at': '2026-12-01T10:00:00Z',
        'updated_at': '2026-12-01T10:00:00Z',
      });
      expect(note.category, SweetJarCategory.studying);
      expect(note.content, 'ربنا يوفقك في المذاكرة 🤍');
    });
  });

  group('SweetJarDrawHelper', () {
    final notes = [
      SweetJarNote(
        id: 'n1',
        coupleId: 'c1',
        authorId: 'u1',
        category: SweetJarCategory.general,
        content: 'Note 1',
        createdAt: DateTime.utc(2026, 12, 1),
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
      SweetJarNote(
        id: 'n2',
        coupleId: 'c1',
        authorId: 'u2',
        category: SweetJarCategory.general,
        content: 'Note 2',
        createdAt: DateTime.utc(2026, 12, 1),
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
      SweetJarNote(
        id: 'n3',
        coupleId: 'c1',
        authorId: 'u1',
        category: SweetJarCategory.morning,
        content: 'Morning Note',
        createdAt: DateTime.utc(2026, 12, 1),
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
    ];

    test('never repeats lastDrawnId when pool has more than 1 note', () {
      String? lastId;
      final rng = math.Random(42);
      for (var i = 0; i < 20; i++) {
        final drawn = SweetJarDrawHelper.drawRandomNote(
          notes: notes,
          categoryFilter: SweetJarCategory.general,
          lastDrawnId: lastId,
          random: rng,
        );
        expect(drawn, isNotNull);
        expect(drawn!.id, isNot(equals(lastId)));
        lastId = drawn.id;
      }
    });

    test('returns single note cleanly when pool size is 1', () {
      final drawn = SweetJarDrawHelper.drawRandomNote(
        notes: notes,
        categoryFilter: SweetJarCategory.morning,
        lastDrawnId: 'n3',
      );
      expect(drawn?.id, 'n3');
    });
  });

  group('SyncMagicEvaluator', () {
    final now = DateTime.utc(2026, 12, 1, 12);

    test('returns false when partner status is null or mismatched', () {
      const me = UserStatus(
        userId: 'u1',
        coupleId: 'c1',
        activityId: ActivityId.studying,
        moodId: MoodId.happy,
      );
      expect(
        SyncMagicEvaluator.isInSync(
          myStatus: me,
          partnerStatus: null,
          now: now,
        ),
        isFalse,
      );

      const partnerDiff = UserStatus(
        userId: 'u2',
        coupleId: 'c1',
        activityId: ActivityId.working,
        moodId: MoodId.calm,
      );
      expect(
        SyncMagicEvaluator.isInSync(
          myStatus: me,
          partnerStatus: partnerDiff,
          now: now,
        ),
        isFalse,
      );
    });

    test('returns true when effective activities match or both are missing_you', () {
      const meStudying = UserStatus(
        userId: 'u1',
        coupleId: 'c1',
        activityId: ActivityId.studying,
        moodId: MoodId.normal,
      );
      const partnerStudying = UserStatus(
        userId: 'u2',
        coupleId: 'c1',
        activityId: ActivityId.studying,
        moodId: MoodId.calm,
      );
      expect(
        SyncMagicEvaluator.isInSync(
          myStatus: meStudying,
          partnerStatus: partnerStudying,
          now: now,
        ),
        isTrue,
      );

      const meMissing = UserStatus(
        userId: 'u1',
        coupleId: 'c1',
        activityId: ActivityId.working,
        moodId: MoodId.missingYou,
      );
      const partnerMissing = UserStatus(
        userId: 'u2',
        coupleId: 'c1',
        activityId: ActivityId.relaxing,
        moodId: MoodId.missingYou,
      );
      expect(
        SyncMagicEvaluator.isInSync(
          myStatus: meMissing,
          partnerStatus: partnerMissing,
          now: now,
        ),
        isTrue,
      );
    });
  });
}
