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
