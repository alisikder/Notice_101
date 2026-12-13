/// Immutable domain entity for a notice.
///
/// Read flag is the single source of truth for whether a notice has been
/// opened/marked read.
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
    this.link,
  });

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;
  final String? link;

  /// Returns the title for the given locale code ('en' or 'bn').
  String titleForLocale(String localeCode) {
    return localeCode == 'bn' ? titleBn : titleEn;
  }

  /// Returns the body for the given locale code ('en' or 'bn').
  String bodyForLocale(String localeCode) {
    return localeCode == 'bn' ? bodyBn : bodyEn;
  }

  /// Returns a copy of this notice with the given fields replaced.
  Notice copyWith({
    String? id,
    String? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    String? publishedAt,
    bool? isRead,
    String? link,
  }) {
    return Notice(
      id: id ?? this.id,
      category: category ?? this.category,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      bodyEn: bodyEn ?? this.bodyEn,
      bodyBn: bodyBn ?? this.bodyBn,
      publishedAt: publishedAt ?? this.publishedAt,
      isRead: isRead ?? this.isRead,
      link: link ?? this.link,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Notice &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          category == other.category &&
          titleEn == other.titleEn &&
          titleBn == other.titleBn &&
          bodyEn == other.bodyEn &&
          bodyBn == other.bodyBn &&
          publishedAt == other.publishedAt &&
          isRead == other.isRead &&
          link == other.link;

  @override
  int get hashCode =>
      id.hashCode ^
      category.hashCode ^
      titleEn.hashCode ^
      titleBn.hashCode ^
      bodyEn.hashCode ^
      bodyBn.hashCode ^
      publishedAt.hashCode ^
      isRead.hashCode ^
      link.hashCode;

  @override
  String toString() {
    return 'Notice(id: $id, category: $category, titleEn: $titleEn, isRead: $isRead)';
  }
}
