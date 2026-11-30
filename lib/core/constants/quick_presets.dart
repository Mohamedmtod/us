import 'activity_ids.dart';
import 'availability_ids.dart';
import 'mood_ids.dart';

/// The 4 locked 1-tap Quick Presets from `docs/PRD.md` section 4.4.
enum QuickPresetId {
  sleeping('🌙', ActivityId.sleeping, MoodId.calm, AvailabilityId.doNotDisturb),
  studying('📚', ActivityId.studying, MoodId.normal, AvailabilityId.replyLater),
  atWork('💼', ActivityId.atWork, MoodId.normal, AvailabilityId.replyLater),
  freeForYou('🤍', ActivityId.relaxing, MoodId.happy, AvailabilityId.available);

  const QuickPresetId(
    this.emoji,
    this.activity,
    this.mood,
    this.availability,
  );

  final String emoji;
  final ActivityId activity;
  final MoodId mood;
  final AvailabilityId availability;
}
