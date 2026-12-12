/// Domain entity for a notice.
///
/// Immutable value object. Freezed generation is added in Phase 2.
class Notice {
  const Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
  });

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;

  /// Returns the title for the given locale code.
  String titleForLocale(String localeCode) {
    return localeCode == 'bn' ? titleBn : titleEn;
  }

  /// Returns the body for the given locale code.
  String bodyForLocale(String localeCode) {
    return localeCode == 'bn' ? bodyBn : bodyEn;
  }
}
