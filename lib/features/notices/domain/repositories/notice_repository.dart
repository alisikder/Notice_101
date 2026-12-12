import 'package:notice101/features/notices/domain/entities/notice.dart';

/// Domain repository contract for notice operations.
///
/// Implemented by the data layer. Presentation depends on this abstraction,
/// never on data-layer classes.
abstract class NoticeRepository {
  /// Fetches all notices.
  Future<List<Notice>> getNotices();

  /// Fetches only unread notices.
  Future<List<Notice>> getUnreadNotices();

  /// Marks a single notice as read.
  Future<void> markNoticeRead(String noticeId);

  /// Marks all notices as read.
  Future<void> markAllNoticesRead();
}
