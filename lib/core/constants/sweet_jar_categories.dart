/// Frozen Sweet Jar categories (`docs/CONTRACTS.md` section 11).
enum SweetJarCategory {
  general('general'),
  missMe('miss_me'),
  sad('sad'),
  studying('studying'),
  morning('morning');

  const SweetJarCategory(this.id);
  final String id;

  static SweetJarCategory fromId(String value) {
    return SweetJarCategory.values.firstWhere(
      (item) => item.id == value,
      orElse: () => SweetJarCategory.general,
    );
  }
}
