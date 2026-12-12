import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

/// Use case: mark a single notice as read.
class MarkNoticeRead {
  MarkNoticeRead(this.repository);

  final NoticeRepository repository;

  Future<void> call(String noticeId) => repository.markNoticeRead(noticeId);
}
