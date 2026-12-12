import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';

/// Domain repository contract for notice operations.
///
/// Implemented by the data layer. Presentation depends on this abstraction,
/// never on data-layer classes.
abstract class NoticeRepository {
  /// Fetches all notices. Returns [NoticeSuccess] with the list, or
  /// [NoticeError] with a [LoadFailure] on failure.
  Future<NoticeResult<List<Notice>>> getNotices();

  /// Fetches only unread notices.
  Future<NoticeResult<List<Notice>>> getUnreadNotices();

  /// Marks a single notice as read. Returns [NoticeSuccess] on success,
  /// [NoticeError] with a [SaveFailure] on failure.
  Future<NoticeResult<void>> markNoticeRead(String noticeId);

  /// Marks all notices as read.
  Future<NoticeResult<void>> markAllNoticesRead();

  /// Current filter selection.
  NoticeFilter get selectedFilter;

  /// Sets the current filter.
  void setFilter(NoticeFilter filter);
}
