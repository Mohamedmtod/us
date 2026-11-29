/// Frozen activity IDs and default expirations from `docs/CONTRACTS.md`.
enum ActivityId {
  studying('studying', Duration(hours: 2)),
  atWork('at_work', Duration(hours: 4)),
  working('working', Duration(hours: 2)),
  onBreak('break', Duration(minutes: 30)),
  sleeping('sleeping', Duration(hours: 8)),
  relaxing('relaxing', null);

  const ActivityId(this.id, this.defaultExpiry);

  final String id;
  final Duration? defaultExpiry;

  static ActivityId fromId(String value) {
    return ActivityId.values.firstWhere(
      (item) => item.id == value,
      orElse: () => ActivityId.relaxing,
    );
  }
}
