import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/core/storage/read_state_storage.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';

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

class FakeRepository implements NoticeRepository {
  FakeRepository({
    this.notices = const <Notice>[],
    this.shouldFailLoad = false,
    this.shouldFailSave = false,
    this.failLoadOnce = false,
    this.failSaveOnce = false,
  });

  final List<Notice> notices;
  bool shouldFailLoad;
  bool shouldFailSave;
  bool failLoadOnce;
  bool failSaveOnce;
  int loadCallCount = 0;
  int saveCallCount = 0;
  int markAllCallCount = 0;
  String? lastMarkedId;

  @override
  Future<NoticeResult<List<Notice>>> getNotices() async {
    loadCallCount++;
    if (shouldFailLoad || failLoadOnce) {
      failLoadOnce = false;
      return const NoticeError(LoadFailure());
    }
    return NoticeSuccess(List<Notice>.unmodifiable(notices));
  }

  @override
  Future<NoticeResult<List<Notice>>> getUnreadNotices() async {
    if (shouldFailLoad || failLoadOnce) {
      failLoadOnce = false;
      return const NoticeError(LoadFailure());
    }
    return NoticeSuccess(
      List<Notice>.unmodifiable(notices.where((n) => !n.isRead).toList()),
    );
  }

  @override
  Future<NoticeResult<void>> markNoticeRead(String noticeId) async {
    saveCallCount++;
    lastMarkedId = noticeId;
    if (shouldFailSave || failSaveOnce) {
      failSaveOnce = false;
      return const NoticeError(SaveFailure());
    }
    return const NoticeSuccess(null);
  }

  @override
  Future<NoticeResult<void>> markNoticeUnread(String noticeId) async {
    saveCallCount++;
    lastMarkedId = noticeId;
    if (shouldFailSave || failSaveOnce) {
      failSaveOnce = false;
      return const NoticeError(SaveFailure());
    }
    return const NoticeSuccess(null);
  }

  @override
  Future<NoticeResult<void>> markAllNoticesRead() async {
    saveCallCount++;
    markAllCallCount++;
    if (shouldFailSave || failSaveOnce) {
      failSaveOnce = false;
      return const NoticeError(SaveFailure());
    }
    return const NoticeSuccess(null);
  }

  @override
  NoticeFilter? get selectedFilter => NoticeFilter.all;

  @override
  void setFilter(NoticeFilter filter) {}
}

List<Notice> _makeNotices({int count = 3}) {
  return List.generate(count, (i) {
    return Notice(
      id: 'n_${i.toString().padLeft(3, '0')}',
      category: 'classes',
      titleEn: 'Notice $i',
      titleBn: 'নোটিস $i',
      bodyEn: 'Body $i',
      bodyBn: 'বডি $i',
      publishedAt: '10:00:00',
      isRead: i % 2 == 0, // even indices are read
    );
  });
}

void main() {
  group('NoticeController', () {
    late FakeRepository repository;
    late DebugFailureController failureController;
    late NoticeController controller;

    setUp(() {
      failureController = DebugFailureController();
      repository = FakeRepository(notices: _makeNotices());
      controller = NoticeController(repository, failureController);
    });

    test('initial status is initial', () {
      expect(controller.state.status, NoticeStatus.initial);
    });

    test('load transitions loading -> data', () async {
      expect(controller.state.status, NoticeStatus.initial);
      await controller.load();
      expect(controller.state.status, NoticeStatus.data);
      expect(controller.state.notices.length, 3);
    });

    test('load failure transitions to error', () async {
      repository.shouldFailLoad = true;
      await controller.load();
      expect(controller.state.status, NoticeStatus.error);
      expect(controller.state.loadError, isA<LoadFailure>());
    });

    test(
      'verification empty state clears filters and loaded notices',
      () async {
        await controller.load();
        controller.setFilter(NoticeFilter.unread);

        controller.setEmptyForVerification();

        expect(controller.state.status, NoticeStatus.empty);
        expect(controller.state.notices, isEmpty);
        expect(controller.state.selectedFilter, isNull);
      },
    );

    test('refresh works after load', () async {
      await controller.load();
      expect(controller.state.isRefreshing, isFalse);
      await controller.refresh();
      expect(controller.state.status, NoticeStatus.data);
      expect(repository.loadCallCount, 2);
    });

    test('unread count derived from all notices', () async {
      await controller.load();
      // notices: read, unread, read => 1 unread
      expect(controller.state.unreadCount, 1);
    });

    test('filter changes visible notices', () async {
      await controller.load();
      controller.setCategory('classes');
      controller.setFilter(NoticeFilter.unread);
      expect(controller.state.selectedFilter, NoticeFilter.unread);
      expect(controller.state.selectedCategory, 'classes');
      expect(controller.state.visibleNotices.length, 1);
    });

    test('selected filter can be toggled off', () async {
      controller.setFilter(NoticeFilter.unread);
      controller.setFilter(NoticeFilter.unread);
      expect(controller.state.selectedFilter, isNull);
    });

    test('toggle expand in place', () async {
      await controller.load();
      final firstId = controller.state.notices.first.id;
      controller.toggleExpand(firstId);
      expect(controller.state.expandedNoticeId, firstId);
      controller.toggleExpand(firstId);
      expect(controller.state.expandedNoticeId, isNull);
    });

    test('optimistic mark-one updates count immediately', () async {
      await controller.load();
      expect(controller.state.unreadCount, 1);

      final unreadId = controller.state.notices.firstWhere((n) => !n.isRead).id;
      // Don't await - verify optimistic update happens before save completes
      final future = controller.markNoticeRead(unreadId);

      // After synchronous optimistic update, count should decrease
      expect(controller.state.unreadCount, 0);
      expect(
        controller.state.notices.firstWhere((n) => n.id == unreadId).isRead,
        isTrue,
      );
      expect(controller.state.expandedNoticeId, unreadId);

      await future;
      expect(controller.state.unreadCount, 0);
    });

    test('failed mark-one restores unread state', () async {
      await controller.load();
      repository.shouldFailSave = true;

      final unreadId = controller.state.notices.firstWhere((n) => !n.isRead).id;
      await controller.markNoticeRead(unreadId);

      // After rollback, notice should be unread again
      final notice = controller.state.notices.firstWhere(
        (n) => n.id == unreadId,
      );
      expect(notice.isRead, isFalse);
      expect(controller.state.unreadCount, 1);
      expect(controller.state.loadError, isA<SaveFailure>());
      expect(controller.state.pendingFailedAction, isNotNull);
    });

    test('double tap does not create duplicate requests', () async {
      await controller.load();
      repository.shouldFailSave = true; // slow down the save

      final unreadId = controller.state.notices.firstWhere((n) => !n.isRead).id;

      // Start a save (will fail, taking time)
      final future1 = controller.markNoticeRead(unreadId);
      // Try to mark same notice again while saving - should be ignored
      controller.markNoticeRead(unreadId);
      controller.markNoticeRead(unreadId);

      await future1;

      // Save should only have been called once
      expect(repository.saveCallCount, 1);
    });

    test('mark-all is ignored while a mark-one save is in flight', () async {
      await controller.load();
      final unreadId = controller.state.notices.firstWhere((n) => !n.isRead).id;

      final markOne = controller.markNoticeRead(unreadId);
      await controller.markAllNoticesRead();

      expect(repository.markAllCallCount, 0);
      await markOne;
      expect(controller.state.unreadCount, 0);
    });

    test('mark-one is ignored while mark-all is in flight', () async {
      await controller.load();
      final unreadId = controller.state.notices.firstWhere((n) => !n.isRead).id;

      final markAll = controller.markAllNoticesRead();
      await controller.markNoticeRead(unreadId);

      expect(repository.markAllCallCount, 1);
      expect(repository.lastMarkedId, isNull);
      await markAll;
      expect(controller.state.unreadCount, 0);
    });

    test('swipe mark-unread persists its state and can be undone', () async {
      await controller.load();
      final readId = controller.state.notices.firstWhere((n) => n.isRead).id;

      await controller.markNoticeUnread(readId);
      expect(
        controller.state.notices.firstWhere((n) => n.id == readId).isRead,
        isFalse,
      );
      expect(controller.state.pendingSwipeAction?.noticeId, readId);

      await controller.undoSwipe();
      expect(
        controller.state.notices.firstWhere((n) => n.id == readId).isRead,
        isTrue,
      );
      expect(controller.state.pendingSwipeAction, isNull);
    });

    test('failed swipe undo can be retried', () async {
      await controller.load();
      final readId = controller.state.notices.firstWhere((n) => n.isRead).id;
      await controller.markNoticeUnread(readId);

      repository.shouldFailSave = true;
      await controller.undoSwipe();
      expect(controller.state.pendingFailedAction?.type, 'undoSwipe');
      expect(
        controller.state.notices.firstWhere((n) => n.id == readId).isRead,
        isFalse,
      );

      repository.shouldFailSave = false;
      await controller.retry();
      expect(
        controller.state.notices.firstWhere((n) => n.id == readId).isRead,
        isTrue,
      );
      expect(controller.state.pendingFailedAction, isNull);
    });

    test('optimistic mark-all sets count to zero immediately', () async {
      await controller.load();
      expect(controller.state.unreadCount, 1);

      final future = controller.markAllNoticesRead();
      // Optimistic: count should be 0 immediately
      expect(controller.state.unreadCount, 0);
      expect(controller.state.notices.every((n) => n.isRead), isTrue);

      await future;
      expect(controller.state.unreadCount, 0);
    });

    test('failed mark-all restores exact previous read flags', () async {
      await controller.load();
      repository.shouldFailSave = true;

      final previousNotices = List<Notice>.from(controller.state.notices);
      await controller.markAllNoticesRead();

      // After rollback, flags should be restored exactly
      expect(controller.state.notices.length, previousNotices.length);
      for (int i = 0; i < previousNotices.length; i++) {
        expect(controller.state.notices[i].isRead, previousNotices[i].isRead);
      }
      expect(controller.state.unreadCount, 1);
      expect(controller.state.loadError, isA<SaveFailure>());
      expect(controller.state.pendingFailedAction, isNotNull);
      expect(controller.state.pendingFailedAction?.type, 'markAll');
    });

    test('retry performs the failed action', () async {
      await controller.load();
      repository.shouldFailSave = true;

      final unreadId = controller.state.notices.firstWhere((n) => !n.isRead).id;
      await controller.markNoticeRead(unreadId);
      expect(controller.state.pendingFailedAction, isNotNull);

      // Clear the failure flag and retry
      repository.shouldFailSave = false;
      await controller.retry();

      // After retry, notice should be read
      final notice = controller.state.notices.firstWhere(
        (n) => n.id == unreadId,
      );
      expect(notice.isRead, isTrue);
      expect(controller.state.pendingFailedAction, isNull);
    });

    test('mark one already read does nothing', () async {
      await controller.load();
      final readId = controller.state.notices.firstWhere((n) => n.isRead).id;
      final callCount = repository.saveCallCount;

      await controller.markNoticeRead(readId);
      expect(repository.saveCallCount, callCount);
    });

    test('mark all when already all read does nothing', () async {
      await controller.load();
      await controller.markAllNoticesRead();
      final callCount = repository.markAllCallCount;

      await controller.markAllNoticesRead();
      expect(repository.markAllCallCount, callCount);
    });
  });
}
