/// Frozen interaction types from `docs/CONTRACTS.md`.
enum InteractionType {
  hug('hug'),
  kiss('kiss'),
  cheerUp('cheer_up'),
  imHere('im_here'),
  thinkingOfYou('thinking_of_you'),
  goodNight('good_night');

  const InteractionType(this.id);

  final String id;

  static InteractionType fromId(String value) {
    return InteractionType.values.firstWhere(
      (item) => item.id == value,
      orElse: () => InteractionType.thinkingOfYou,
    );
  }
}

/// Request lifecycle status for `public.interactions` (ADR-ENV-15).
enum InteractionRequestStatus {
  sent('sent'),
  accepted('accepted'),
  rejected('rejected');

  const InteractionRequestStatus(this.id);

  final String id;

  static InteractionRequestStatus fromId(String? value) {
    return InteractionRequestStatus.values.firstWhere(
      (item) => item.id == value,
      orElse: () => InteractionRequestStatus.sent,
    );
  }
}

/// Optional variant for `kiss` requests (ADR-ENV-15).
enum KissVariant {
  cheek('cheek'),
  head('head');

  const KissVariant(this.id);

  final String id;

  static KissVariant? fromId(String? value) {
    if (value == null) return null;
    for (final item in KissVariant.values) {
      if (item.id == value) return item;
    }
    return null;
  }
}

/// Requestable interaction helper.
extension InteractionTypeRequestX on InteractionType {
  bool get isRequestable =>
      this == InteractionType.hug || this == InteractionType.kiss;
}
