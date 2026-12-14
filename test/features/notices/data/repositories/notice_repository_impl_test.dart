import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/core/storage/read_state_storage.dart';
import 'package:notice101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

class InMemoryReadStateStorage implements ReadStateStorage {
  InMemoryReadStateStorage();
  final Map<String, bool> _flags = {};

  @override
  Future<Map<String, bool>> getReadFlags() async => Map.of(_flags);

  @override
  Future<void> saveReadFlags(Map<String, bool> readFlags) async {
    _flags
      ..clear()
      ..addAll(readFlags);
  }

  @override
  Future<void> markRead(String noticeId) async {
    _flags[noticeId] = true;
  }

  @override
  Future<void> markUnread(String noticeId) async {
    _flags[noticeId] = false;
  }

  @override
  Future<void> clear() async {
    _flags.clear();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NoticeRepositoryImpl', () {
    late NoticeRepository repository;
    late DebugFailureController failureController;
    late MockNoticeApi api;
    late InMemoryReadStateStorage storage;

    setUp(() {
      failureController = DebugFailureController();
      storage = InMemoryReadStateStorage();
      api = MockNoticeApi(
        delay: Duration.zero,
        failureController: failureController,
      );
      repository = NoticeRepositoryImpl(api, storage);
    });

    test('getNotices returns NoticeSuccess with 12 notices', () async {
      final result = await repository.getNotices();
      expect(result, isA<NoticeSuccess<List<Notice>>>());
      final notices = (result as NoticeSuccess<List<Notice>>).data;
      expect(notices.length, 12);
    });

    test('getUnreadNotices returns only unread notices', () async {
      final allResult = await repository.getNotices();
      final allNotices = (allResult as NoticeSuccess<List<Notice>>).data;
      final expectedUnread = allNotices.where((n) => !n.isRead).length;

      final unreadResult = await repository.getUnreadNotices();
      expect(unreadResult, isA<NoticeSuccess<List<Notice>>>());
      final unreadNotices = (unreadResult as NoticeSuccess<List<Notice>>).data;
      expect(unreadNotices.length, expectedUnread);
      for (final n in unreadNotices) {
        expect(n.isRead, isFalse);
      }
    });

    test('markNoticeRead returns NoticeSuccess', () async {
      final allResult = await repository.getNotices();
      final allNotices = (allResult as NoticeSuccess<List<Notice>>).data;
      final unreadId = allNotices.firstWhere((n) => !n.isRead).id;

      final result = await repository.markNoticeRead(unreadId);
      expect(result, isA<NoticeSuccess<void>>());
    });

    test('markAllNoticesRead returns NoticeSuccess', () async {
      final result = await repository.markAllNoticesRead();
      expect(result, isA<NoticeSuccess<void>>());
    });

    test('load failure returns NoticeError with LoadFailure', () async {
      failureController.enableFailNextLoad();
      final result = await repository.getNotices();
      expect(result, isA<NoticeError<List<Notice>>>());
      final error = (result as NoticeError<List<Notice>>).failure;
      expect(error, isA<LoadFailure>());

      // Flag consumed - next call succeeds
      final result2 = await repository.getNotices();
      expect(result2, isA<NoticeSuccess<List<Notice>>>());
    });

    test('save failure returns NoticeError with SaveFailure', () async {
      final allResult = await repository.getNotices();
      final allNotices = (allResult as NoticeSuccess<List<Notice>>).data;
      final unreadId = allNotices.firstWhere((n) => !n.isRead).id;

      failureController.enableFailNextSave();
      final result = await repository.markNoticeRead(unreadId);
      expect(result, isA<NoticeError<void>>());
      final error = (result as NoticeError<void>).failure;
      expect(error, isA<SaveFailure>());

      // Flag consumed - next call succeeds
      final result2 = await repository.markNoticeRead(unreadId);
      expect(result2, isA<NoticeSuccess<void>>());
    });

    test('filter default is null', () async {
      expect(repository.selectedFilter, isNull);
    });

    test('setFilter toggles filter', () async {
      repository.setFilter(NoticeFilter.unread);
      expect(repository.selectedFilter, NoticeFilter.unread);
      repository.setFilter(NoticeFilter.unread);
      expect(repository.selectedFilter, isNull);
    });

    test('persisted read flags are merged on startup', () async {
      // Mark a notice read via repository (persists to storage)
      final allResult = await repository.getNotices();
      final allNotices = (allResult as NoticeSuccess<List<Notice>>).data;
      final unreadId = allNotices.firstWhere((n) => !n.isRead).id;
      await repository.markNoticeRead(unreadId);

      // Create a new repository with the same storage (simulates restart)
      final api2 = MockNoticeApi(
        delay: Duration.zero,
        failureController: DebugFailureController(),
      );
      final repo2 = NoticeRepositoryImpl(api2, storage);
      final result2 = await repo2.getNotices();
      final notices2 = (result2 as NoticeSuccess<List<Notice>>).data;
      final restartedNotice = notices2.firstWhere((n) => n.id == unreadId);
      expect(restartedNotice.isRead, isTrue);
    });

    test('failed save does not persist optimistic state', () async {
      final allResult = await repository.getNotices();
      final allNotices = (allResult as NoticeSuccess<List<Notice>>).data;
      final unreadId = allNotices.firstWhere((n) => !n.isRead).id;

      failureController.enableFailNextSave();
      final result = await repository.markNoticeRead(unreadId);
      expect(result, isA<NoticeError<void>>());

      // Notice should still be unread in storage
      final storedFlags = await storage.getReadFlags();
      expect(storedFlags[unreadId], isNot(true));
    });

    test('persisted unread override survives a new repository', () async {
      final result = await repository.getNotices();
      final notices = (result as NoticeSuccess<List<Notice>>).data;
      final readId = notices.firstWhere((notice) => notice.isRead).id;

      await repository.markNoticeUnread(readId);

      final api2 = MockNoticeApi(
        delay: Duration.zero,
        failureController: DebugFailureController(),
      );
      final repo2 = NoticeRepositoryImpl(api2, storage);
      final restarted = await repo2.getNotices();
      final notice = (restarted as NoticeSuccess<List<Notice>>).data.firstWhere(
        (notice) => notice.id == readId,
      );

      expect(notice.isRead, isFalse);
    });
  });
}
