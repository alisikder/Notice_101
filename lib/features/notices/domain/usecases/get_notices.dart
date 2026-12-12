import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

/// Use case: fetch all notices from the repository.
class GetNotices {
  GetNotices(this.repository);

  final NoticeRepository repository;

  Future<NoticeResult<List<Notice>>> call() => repository.getNotices();
}
