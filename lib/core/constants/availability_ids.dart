/// Frozen availability IDs from `docs/CONTRACTS.md`.
enum AvailabilityId {
  available('available'),
  replyLater('reply_later'),
  doNotDisturb('do_not_disturb');

  const AvailabilityId(this.id);

  final String id;

  static AvailabilityId fromId(String value) {
    return AvailabilityId.values.firstWhere(
      (item) => item.id == value,
      orElse: () => AvailabilityId.available,
    );
  }
}
