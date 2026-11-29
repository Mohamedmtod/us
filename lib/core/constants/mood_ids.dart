/// Frozen mood IDs from `docs/CONTRACTS.md`.
enum MoodId {
  normal('normal'),
  happy('happy'),
  calm('calm'),
  sad('sad'),
  upset('upset'),
  missingYou('missing_you');

  const MoodId(this.id);

  final String id;

  static MoodId fromId(String value) {
    return MoodId.values.firstWhere(
      (item) => item.id == value,
      orElse: () => MoodId.normal,
    );
  }
}
