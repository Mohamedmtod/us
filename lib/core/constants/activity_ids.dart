import '../../data/models/user_model.dart';

/// Frozen + ADR-ENV-19 activity IDs and default expirations from `docs/CONTRACTS.md`.
enum ActivityId {
  studying('studying', Duration(hours: 2)),
  atWork('at_work', Duration(hours: 4)),
  working('working', Duration(hours: 2)),
  coding('coding', Duration(hours: 2)),
  homework('homework', Duration(hours: 2)),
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

  /// Role-tailored realistic activity buttons shown on HomeScreen (ADR-ENV-19).
  static List<ActivityId> forAvatar(AvatarType avatar) {
    switch (avatar) {
      case AvatarType.boy:
        return const [
          ActivityId.studying,
          ActivityId.atWork,
          ActivityId.coding,
          ActivityId.onBreak,
          ActivityId.sleeping,
          ActivityId.relaxing,
        ];
      case AvatarType.girl:
        return const [
          ActivityId.studying,
          ActivityId.atWork,
          ActivityId.coding,
          ActivityId.homework,
          ActivityId.working,
          ActivityId.onBreak,
          ActivityId.sleeping,
          ActivityId.relaxing,
        ];
    }
  }
}
