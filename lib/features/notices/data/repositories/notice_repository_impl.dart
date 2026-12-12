import 'package:notice101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice101/core/storage/read_state_storage.dart';

/// Repository implementation backed by the mock API and local storage.
///
/// Real behaviour is added in Phases 3 and 4.
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this.api, this.storage);

  final MockNoticeApi api;
  final ReadStateStorage storage;

  @override
  Future<List<Notice>> getNotices() async {
    final dtos = await api.fetchAll();
    return dtos.map((dto) => dto.toDomain()).toList();
  }

  @override
  Future<List<Notice>> getUnreadNotices() async {
    final dtos = await api.fetchUnread();
    return dtos.map((dto) => dto.toDomain()).toList();
  }

  @override
  Future<void> markNoticeRead(String noticeId) async {
    await api.markRead(noticeId);
  }

  @override
  Future<void> markAllNoticesRead() async {
    await api.markAllRead();
  }
}
