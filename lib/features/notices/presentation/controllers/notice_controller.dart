import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/debug/debug_failure_controller.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';

/// Sentinel used by [NoticeState.copyWith] to distinguish "not provided"
/// from "explicitly set to null" for nullable fields.
class _Unset {
  const _Unset();
}

const _unset = _Unset();

/// Describes a swipe action that can be undone.
class PendingSwipeAction {
  const PendingSwipeAction({required this.noticeId, required this.wasRead});

  final String noticeId;
  final bool wasRead;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingSwipeAction &&
          runtimeType == other.runtimeType &&
          noticeId == other.noticeId &&
          wasRead == other.wasRead;

  @override
  int get hashCode => noticeId.hashCode ^ wasRead.hashCode;
}

/// Immutable screen state.
///
/// All derived values are computed from the canonical fields; there are no
/// competing sources of truth for read flags.
class NoticeState {
  const NoticeState({
    this.notices = const <Notice>[],
    this.selectedFilter,
    this.selectedCategory,
    this.expandedNoticeId,
    this.status = NoticeStatus.initial,
    this.loadError,
    this.savingNoticeIds = const <String>{},
    this.isSavingAll = false,
    this.pendingFailedAction,
    this.pendingSwipeAction,
    this.isRefreshing = false,
  });

  final List<Notice> notices;
  final NoticeFilter? selectedFilter;
  final String? selectedCategory;
  final String? expandedNoticeId;
  final NoticeStatus status;
  final NoticeFailure? loadError;
  final Set<String> savingNoticeIds;
  final bool isSavingAll;
  final PendingFailedAction? pendingFailedAction;
  final PendingSwipeAction? pendingSwipeAction;
  final bool isRefreshing;

  /// Notices visible after applying the current filter and optional category.
  List<Notice> get visibleNotices {
    var filtered = notices;
    if (selectedFilter == NoticeFilter.unread) {
      filtered = filtered.where((n) => !n.isRead).toList();
    }
    if (selectedCategory != null && selectedCategory!.isNotEmpty) {
      filtered = filtered.where((n) => n.category == selectedCategory).toList();
    }
    return List<Notice>.unmodifiable(filtered);
  }

  /// Unread count derived from ALL canonical notices (not just filtered).
  int get unreadCount => notices.where((n) => !n.isRead).length;

  /// Whether any save operation is in progress.
  bool get isAnySaving => savingNoticeIds.isNotEmpty || isSavingAll;

  NoticeState copyWith({
    List<Notice>? notices,
    NoticeFilter? selectedFilter,
    Object? selectedCategory,
    Object? expandedNoticeId,
    NoticeStatus? status,
    Object? loadError,
    Set<String>? savingNoticeIds,
    bool? isSavingAll,
    Object? pendingFailedAction,
    Object? pendingSwipeAction,
    bool? isRefreshing,
    bool clearError = false,
    bool clearPending = false,
  }) {
    return NoticeState(
      notices: notices ?? this.notices,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      selectedCategory: _resolveString(selectedCategory, this.selectedCategory),
      expandedNoticeId: _resolveString(expandedNoticeId, this.expandedNoticeId),
      status: status ?? this.status,
      loadError: clearError
          ? null
          : _resolveNoticeFailure(loadError, this.loadError),
      savingNoticeIds: savingNoticeIds ?? this.savingNoticeIds,
      isSavingAll: isSavingAll ?? this.isSavingAll,
      pendingFailedAction: clearPending
          ? null
          : _resolvePendingFailedAction(
              pendingFailedAction,
              this.pendingFailedAction,
            ),
      pendingSwipeAction: clearPending
          ? null
          : _resolvePendingSwipeAction(
              pendingSwipeAction,
              this.pendingSwipeAction,
            ),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  static String? _resolveString(Object? value, String? current) {
    if (identical(value, _unset)) return current;
    return value as String?;
  }

  static NoticeFailure? _resolveNoticeFailure(
    Object? value,
    NoticeFailure? current,
  ) {
    if (identical(value, _unset)) return current;
    return value as NoticeFailure?;
  }

  static PendingFailedAction? _resolvePendingFailedAction(
    Object? value,
    PendingFailedAction? current,
  ) {
    if (identical(value, _unset)) return current;
    return value as PendingFailedAction?;
  }

  static PendingSwipeAction? _resolvePendingSwipeAction(
    Object? value,
    PendingSwipeAction? current,
  ) {
    if (identical(value, _unset)) return current;
    return value as PendingSwipeAction?;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NoticeState || runtimeType != other.runtimeType) return false;
    if (notices.length != other.notices.length) return false;
    for (int i = 0; i < notices.length; i++) {
      if (notices[i] != other.notices[i]) return false;
    }
    return selectedFilter == other.selectedFilter &&
        selectedCategory == other.selectedCategory &&
        expandedNoticeId == other.expandedNoticeId &&
        status == other.status &&
        loadError == other.loadError &&
        savingNoticeIds.length == other.savingNoticeIds.length &&
        savingNoticeIds.every(other.savingNoticeIds.contains) &&
        isSavingAll == other.isSavingAll &&
        pendingFailedAction == other.pendingFailedAction &&
        pendingSwipeAction == other.pendingSwipeAction &&
        isRefreshing == other.isRefreshing;
  }

  @override
  int get hashCode =>
      notices.hashCode ^
      selectedFilter.hashCode ^
      selectedCategory.hashCode ^
      expandedNoticeId.hashCode ^
      status.hashCode ^
      loadError.hashCode ^
      savingNoticeIds.hashCode ^
      isSavingAll.hashCode ^
      pendingFailedAction.hashCode ^
      pendingSwipeAction.hashCode ^
      isRefreshing.hashCode;
}

/// Status of the screen's loading lifecycle.
enum NoticeStatus { initial, loading, data, empty, error }

/// Describes a failed action that can be retried.
class PendingFailedAction {
  const PendingFailedAction({required this.type, required this.targetId});

  /// Either 'markOne' or 'markAll'.
  final String type;

  /// The notice ID involved (null for markAll).
  final String? targetId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingFailedAction &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          targetId == other.targetId;

  @override
  int get hashCode => type.hashCode ^ targetId.hashCode;
}

/// Controller for all notices state and actions.
///
/// Business logic lives here, never in widgets. All state transitions are
/// immutable and predictable.
class NoticeController extends StateNotifier<NoticeState> {
  NoticeController(this.repository, this.debugFailureController)
    : super(const NoticeState(status: NoticeStatus.initial));

  final NoticeRepository repository;
  final DebugFailureController debugFailureController;

  /// Whether a mark-one read is in progress for the given notice ID.
  bool _isSavingOne(String id) => state.savingNoticeIds.contains(id);

  // ------------------------------------------------------------------
  // Initial load / refresh
  // ------------------------------------------------------------------

  Future<void> load({bool isRefreshing = false}) async {
    if (state.status == NoticeStatus.loading && !isRefreshing) return;

    state = state.copyWith(
      status: NoticeStatus.loading,
      isRefreshing: isRefreshing,
      clearError: true,
      clearPending: true,
    );

    final result = await repository.getNotices();

    if (result is NoticeSuccess<List<Notice>>) {
      state = state.copyWith(
        notices: List<Notice>.unmodifiable(result.data),
        status: NoticeStatus.data,
        loadError: null,
        isRefreshing: false,
      );
    } else {
      final error = (result as NoticeError<List<Notice>>).failure;
      state = state.copyWith(
        status: NoticeStatus.error,
        loadError: error,
        isRefreshing: false,
      );
    }
  }

  Future<void> refresh() async {
    await load(isRefreshing: true);
  }

  /// Sets a deterministic empty state for assessment verification.
  void setEmptyForVerification() {
    state = state.copyWith(
      notices: const <Notice>[],
      status: NoticeStatus.empty,
      isRefreshing: false,
      clearError: true,
      clearPending: true,
    );
  }

  // ------------------------------------------------------------------
  // Filter (toggleable)
  // ------------------------------------------------------------------

  void setFilter(NoticeFilter filter) {
    // Toggle: clicking the same filter deselects it (shows all).
    if (state.selectedFilter == filter) {
      state = state.copyWith(selectedFilter: null);
    } else {
      state = state.copyWith(selectedFilter: filter);
    }
  }

  // ------------------------------------------------------------------
  // Expand / collapse in place
  // ------------------------------------------------------------------

  void toggleExpand(String noticeId) {
    final isCollapsing = state.expandedNoticeId == noticeId;
    state = state.copyWith(expandedNoticeId: isCollapsing ? null : noticeId);
  }

  // ------------------------------------------------------------------
  // Category filter (optional bonus)
  // ------------------------------------------------------------------

  void setCategory(String? category) {
    if (state.selectedCategory == category) return;
    state = state.copyWith(selectedCategory: category);
  }

  // ------------------------------------------------------------------
  // Swipe to mark read/unread with undo (bonus)
  // ------------------------------------------------------------------

  /// Swipe a notice to toggle its read state with undo support.
  Future<void> swipeToggleRead(String noticeId) async {
    final notice = state.notices.firstWhere(
      (n) => n.id == noticeId,
      orElse: () => throw StateError('Notice $noticeId not found'),
    );

    final wasRead = notice.isRead;
    final newIsRead = !wasRead;

    // Snapshot previous state.
    final previousNotices = List<Notice>.from(state.notices);

    // Optimistic update: toggle read immediately.
    state = state.copyWith(
      notices: state.notices.map((n) {
        if (n.id == noticeId) {
          return n.copyWith(isRead: newIsRead);
        }
        return n;
      }).toList(),
      pendingSwipeAction: PendingSwipeAction(
        noticeId: noticeId,
        wasRead: wasRead,
      ),
      clearError: true,
      clearPending: true,
    );

    // Send to repository.
    final result = newIsRead
        ? await repository.markNoticeRead(noticeId)
        : await repository.markNoticeUnread(noticeId);

    // Remove pending swipe action.
    state = state.copyWith(pendingSwipeAction: null);

    if (result is NoticeSuccess<void>) {
      // Persist handled by repository.
      state = state.copyWith(clearPending: true);
    } else {
      // Rollback: restore previous state.
      final error = (result as NoticeError<void>).failure;
      state = state.copyWith(
        notices: previousNotices,
        loadError: error,
        pendingFailedAction: PendingFailedAction(
          type: 'swipe',
          targetId: noticeId,
        ),
        clearError: false,
      );
    }
  }

  /// Undo a pending swipe action.
  Future<void> undoSwipe() async {
    final pending = state.pendingSwipeAction;
    if (pending == null) return;

    final noticeId = pending.noticeId;
    final wasRead = pending.wasRead;

    // Snapshot current state.
    final previousNotices = List<Notice>.from(state.notices);

    // Restore previous read state.
    state = state.copyWith(
      notices: state.notices.map((n) {
        if (n.id == noticeId) {
          return n.copyWith(isRead: wasRead);
        }
        return n;
      }).toList(),
      pendingSwipeAction: null,
      clearError: true,
      clearPending: true,
    );

    // Send the opposite action to repository.
    final result = wasRead
        ? await repository.markNoticeUnread(noticeId)
        : await repository.markNoticeRead(noticeId);

    if (result is NoticeError<void>) {
      // Repository failed - restore the optimistic (swiped) state.
      state = state.copyWith(
        notices: previousNotices,
        loadError: result.failure,
        pendingFailedAction: PendingFailedAction(
          type: 'swipe_undo',
          targetId: noticeId,
        ),
        clearError: false,
      );
    } else {
      state = state.copyWith(clearPending: true);
    }
  }

  // ------------------------------------------------------------------
  // Optimistic mark-one-read
  // ------------------------------------------------------------------

  Future<void> markNoticeRead(String noticeId) async {
    // Ignore if already saving (double-tap protection).
    if (_isSavingOne(noticeId)) return;
    // Ignore if already read.
    final notice = state.notices.firstWhere(
      (n) => n.id == noticeId,
      orElse: () => throw StateError('Notice $noticeId not found'),
    );
    if (notice.isRead) return;

    // Snapshot previous state.
    final previousNotices = List<Notice>.from(state.notices);

    // Optimistic update: mark read immediately.
    state = state.copyWith(
      notices: state.notices.map((n) {
        if (n.id == noticeId) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList(),
      savingNoticeIds: {...state.savingNoticeIds, noticeId},
      expandedNoticeId: noticeId,
      clearError: true,
      clearPending: true,
    );

    final result = await repository.markNoticeRead(noticeId);

    // Remove from saving set regardless of outcome.
    state = state.copyWith(
      savingNoticeIds: state.savingNoticeIds..remove(noticeId),
    );

    if (result is NoticeSuccess<void>) {
      // Persist already handled by repository (storage.markRead).
      state = state.copyWith(clearPending: true);
    } else {
      // Rollback: restore previous state.
      final error = (result as NoticeError<void>).failure;
      state = state.copyWith(
        notices: previousNotices,
        loadError: error,
        pendingFailedAction: PendingFailedAction(
          type: 'markOne',
          targetId: noticeId,
        ),
        clearError: false,
      );
    }
  }

  // ------------------------------------------------------------------
  // Optimistic mark-all-read
  // ------------------------------------------------------------------

  Future<void> markAllNoticesRead() async {
    // Ignore if another mark-all is running.
    if (state.isSavingAll) return;

    final unreadNotices = state.notices.where((n) => !n.isRead).toList();
    if (unreadNotices.isEmpty) return;

    // Snapshot all affected flags.
    final previousNotices = List<Notice>.from(state.notices);

    // Optimistic update: mark all read immediately.
    state = state.copyWith(
      notices: state.notices.map((n) => n.copyWith(isRead: true)).toList(),
      isSavingAll: true,
      expandedNoticeId: null,
      clearError: true,
      clearPending: true,
    );

    final result = await repository.markAllNoticesRead();

    state = state.copyWith(isSavingAll: false);

    if (result is NoticeSuccess<void>) {
      state = state.copyWith(clearPending: true);
    } else {
      // Rollback: restore exact previous read flags.
      final error = (result as NoticeError<void>).failure;
      state = state.copyWith(
        notices: previousNotices,
        loadError: error,
        pendingFailedAction: PendingFailedAction(
          type: 'markAll',
          targetId: null,
        ),
        clearError: false,
      );
    }
  }

  // ------------------------------------------------------------------
  // Retry
  // ------------------------------------------------------------------

  Future<void> retry() async {
    final pending = state.pendingFailedAction;
    if (pending == null) return;

    if (pending.type == 'markOne' && pending.targetId != null) {
      await markNoticeRead(pending.targetId!);
    } else if (pending.type == 'markAll') {
      await markAllNoticesRead();
    } else if (pending.type == 'swipe' && pending.targetId != null) {
      await swipeToggleRead(pending.targetId!);
    } else if (pending.type == 'swipe_undo' && pending.targetId != null) {
      await undoSwipe();
    }
  }
}
