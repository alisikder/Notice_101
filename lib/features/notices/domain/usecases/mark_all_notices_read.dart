import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

/// Use case: mark all notices as read.
class MarkAllNoticesRead {
  MarkAllNoticesRead(this.repository);

  final NoticeRepository repository;

  Future<void> call() => repository.markAllNoticesRead();
}
