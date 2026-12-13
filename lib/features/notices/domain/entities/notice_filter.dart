/// Filter for the notices list: All, Unread, or null (no filter).
enum NoticeFilter {
  all,
  unread;

  /// Returns the display label key for localization.
  String get labelKey => switch (this) {
    NoticeFilter.all => 'filter_all',
    NoticeFilter.unread => 'filter_unread',
  };
}
