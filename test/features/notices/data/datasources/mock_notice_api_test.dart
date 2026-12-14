import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/features/notices/data/datasources/mock_notice_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MockNoticeApi', () {
    late MockNoticeApi api;
    late DebugFailureController failureController;

    setUp(() {
      failureController = DebugFailureController();
      api = MockNoticeApi(
        delay: Duration.zero,
        failureController: failureController,
      );
    });

    test('loads exactly 12 notices', () async {
      final notices = await api.fetchAll();
      expect(notices.length, 12);
    });

    test('every notice has unique id and all required fields', () async {
      final notices = await api.fetchAll();
      final ids = notices.map((n) => n.id).toList();
      expect(ids.toSet().length, 12);
      for (final dto in notices) {
        expect(dto.id, isNotEmpty);
        expect(dto.category, isNotEmpty);
        expect(dto.titleEn, isNotEmpty);
        expect(dto.titleBn, isNotEmpty);
        expect(dto.bodyEn, isNotEmpty);
        expect(dto.bodyBn, isNotEmpty);
        expect(dto.publishedAt, isNotEmpty);
      }
    });

    test('both language fields are non-empty', () async {
      final notices = await api.fetchAll();
      for (final dto in notices) {
        expect(dto.titleEn.isNotEmpty, isTrue);
        expect(dto.titleBn.isNotEmpty, isTrue);
        expect(dto.bodyEn.isNotEmpty, isTrue);
        expect(dto.bodyBn.isNotEmpty, isTrue);
      }
    });

    test('categories include classes, general, and exams', () async {
      final notices = await api.fetchAll();
      final categories = notices.map((n) => n.category).toSet();
      expect(categories, contains('classes'));
      expect(categories, contains('general'));
      expect(categories, contains('exams'));
    });

    test('includes mix of read and unread records', () async {
      final notices = await api.fetchAll();
      final readCount = notices.where((n) => n.isRead).length;
      final unreadCount = notices.where((n) => !n.isRead).length;
      expect(readCount, greaterThan(0));
      expect(unreadCount, greaterThan(0));
      expect(readCount + unreadCount, 12);
    });

    test('unread filter returns only unread notices', () async {
      final all = await api.fetchAll();
      final unread = await api.fetchUnread();
      final expectedUnread = all.where((n) => !n.isRead).length;
      expect(unread.length, expectedUnread);
      for (final dto in unread) {
        expect(dto.isRead, isFalse);
      }
    });

    test('markRead sets isRead to true', () async {
      final all = await api.fetchAll();
      final unreadNotice = all.firstWhere((n) => !n.isRead);
      final updated = await api.markRead(unreadNotice.id);
      expect(updated.isRead, true);
      expect(updated.id, unreadNotice.id);
    });

    test(
      'read overrides are reversible and affect the unread filter',
      () async {
        final all = await api.fetchAll();
        final readNotice = all.firstWhere((notice) => notice.isRead);

        await api.markUnread(readNotice.id);
        expect(
          (await api.fetchAll())
              .firstWhere((notice) => notice.id == readNotice.id)
              .isRead,
          isFalse,
        );
        expect(
          (await api.fetchUnread()).map((notice) => notice.id),
          contains(readNotice.id),
        );

        await api.markRead(readNotice.id);
        expect(
          (await api.fetchUnread()).map((notice) => notice.id),
          isNot(contains(readNotice.id)),
        );
      },
    );

    test('markAllRead marks all unread as read', () async {
      final all = await api.fetchAll();
      final initialUnread = all.where((n) => !n.isRead).length;
      final updated = await api.markAllRead();
      expect(updated, initialUnread);

      final after = await api.fetchAll();
      expect(after.where((n) => !n.isRead).length, 0);
    });

    test('markRead on already-read notice keeps it read', () async {
      final all = await api.fetchAll();
      final readNotice = all.firstWhere((n) => n.isRead);
      final updated = await api.markRead(readNotice.id);
      expect(updated.isRead, true);
    });

    test('failNextLoad fails once then resets', () async {
      failureController.enableFailNextLoad();

      // First call fails
      expect(api.fetchAll(), throwsA(isA<LoadApiException>()));

      // Second call succeeds (flag consumed and reset)
      final notices = await api.fetchAll();
      expect(notices.length, 12);
    });

    test('failNextLoad works after the API has initialized', () async {
      await api.fetchAll();
      failureController.enableFailNextLoad();

      await expectLater(api.fetchAll(), throwsA(isA<LoadApiException>()));
      expect((await api.fetchAll()).length, 12);
    });

    test('failNextSave fails once then resets', () async {
      final all = await api.fetchAll();
      final unreadNotice = all.firstWhere((n) => !n.isRead);

      failureController.enableFailNextSave();

      // First save fails
      expect(api.markRead(unreadNotice.id), throwsA(isA<SaveApiException>()));

      // Second save succeeds (flag consumed and reset)
      final updated = await api.markRead(unreadNotice.id);
      expect(updated.isRead, true);
    });

    test('configurable delay is applied', () async {
      final slowApi = MockNoticeApi(
        delay: const Duration(milliseconds: 50),
        failureController: DebugFailureController(),
      );
      final stopwatch = Stopwatch()..start();
      await slowApi.fetchAll();
      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(40));
    });

    test('delay is applied to subsequent loads too', () async {
      final slowApi = MockNoticeApi(
        delay: const Duration(milliseconds: 50),
        failureController: DebugFailureController(),
      );
      await slowApi.fetchAll();

      final stopwatch = Stopwatch()..start();
      await slowApi.fetchAll();
      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(40));
    });

    test('delay can be configured to 5 seconds', () async {
      final fiveSecApi = MockNoticeApi(
        delay: const Duration(seconds: 5),
        failureController: DebugFailureController(),
      );
      // We don't actually wait 5s in tests; just verify the delay is set.
      expect(fiveSecApi.delay, const Duration(seconds: 5));
    });
  });
}
