import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NoticeRepositoryImpl', () {
    late NoticeRepository repository;
    late DebugFailureController failureController;

    setUp(() {
      failureController = DebugFailureController();
      final api = MockNoticeApi(
        delay: Duration.zero,
        failureController: failureController,
      );
      repository = NoticeRepositoryImpl(api);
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

    test('filter default is all', () async {
      expect(repository.selectedFilter, NoticeFilter.all);
    });

    test('setFilter changes selected filter', () async {
      repository.setFilter(NoticeFilter.unread);
      expect(repository.selectedFilter, NoticeFilter.unread);
    });
  });
}
