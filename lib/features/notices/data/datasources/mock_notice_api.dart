import 'package:notice101/features/notices/data/models/notice_dto.dart';

/// Mock notice data source.
///
/// Injectable fake API implementation. Real behaviour is added in Phase 3.
abstract class MockNoticeApi {
  Future<List<NoticeDto>> fetchAll();
  Future<List<NoticeDto>> fetchUnread();
  Future<NoticeDto> markRead(String id);
  Future<int> markAllRead();
}
