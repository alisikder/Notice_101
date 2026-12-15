import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/app.dart';
import 'package:notice101/app/providers.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/presentation/providers/notice_providers.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_filters.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_skeleton.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_empty_state.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_error_state.dart';
import 'package:notice101/features/notices/presentation/widgets/unread_count_badge.dart';

/// Single-screen notices page.
///
/// No detail route exists — notices expand in place on this same screen.
class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(noticeControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(noticeControllerProvider);
    final notifier = ref.read(noticeControllerProvider.notifier);

    // Show snackbar for failed save with Retry.
    ref.listen(noticeControllerProvider, (previous, next) {
      if (next.pendingFailedAction != null &&
          previous?.pendingFailedAction != next.pendingFailedAction) {
        _showSaveFailureSnackBar(context, notifier);
      }
    });

    // Show undo snackbar for swipe actions.
    ref.listen(noticeControllerProvider, (previous, next) {
      if (next.pendingSwipeAction != null &&
          previous?.pendingSwipeAction != next.pendingSwipeAction) {
        _showSwipeUndoSnackBar(context, notifier);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: kDebugMode ? () => _showDebugDialog(context, ref) : null,
          child: Text(context.tr('app_title')),
        ),
        centerTitle: false,
        actions: [
          // Mark all read — disabled while any read-state save is in flight.
          TextButton(
            onPressed: state.isAnySaving || state.unreadCount == 0
                ? null
                : () => notifier.markAllNoticesRead(),
            child: Text(
              context.tr('mark_all_read'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Language switch.
          IconButton(
            icon: const Icon(Icons.translate),
            tooltip: context.tr('language'),
            onPressed: () => _showLanguageDialog(context),
          ),
          const SizedBox(width: AppSpacing.xs),
          // Theme switch.
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.light
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            tooltip: context.tr('theme'),
            onPressed: () {
              final current = ref.read(themeModeProvider);
              ref.read(themeModeProvider.notifier).state =
                  current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => notifier.refresh(),
        child: _buildBody(context, ref, state, notifier),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    NoticeState state,
    NoticeController notifier,
  ) {
    switch (state.status) {
      case NoticeStatus.initial:
      case NoticeStatus.loading:
        return _LoadingView();
      case NoticeStatus.error:
        return _ScrollableFeedbackView(
          child: NoticesErrorState(
            onRetry: () => notifier.load(),
            error: state.loadError,
          ),
        );
      case NoticeStatus.empty:
        return _ScrollableFeedbackView(
          child: NoticesEmptyState(
            filter: state.selectedFilter,
            category: state.selectedCategory,
          ),
        );
      case NoticeStatus.data:
        if (state.notices.isEmpty) {
          return _ScrollableFeedbackView(
            child: NoticesEmptyState(
              filter: state.selectedFilter,
              category: state.selectedCategory,
            ),
          );
        }
        return _NoticesListView(state: state, notifier: notifier);
    }
  }

  void _showSaveFailureSnackBar(
    BuildContext context,
    NoticeController notifier,
  ) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('save_failed')),
        action: SnackBarAction(
          label: context.tr('retry_save'),
          onPressed: notifier.retry,
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSwipeUndoSnackBar(BuildContext context, NoticeController notifier) {
    final pending = ref.read(noticeControllerProvider).pendingSwipeAction;
    if (pending == null) return;

    final wasRead = pending.wasRead;
    final actionText = wasRead
        ? context.tr('undo_mark_unread')
        : context.tr('undo_mark_read');

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasRead
              ? context.tr('notice_marked_unread')
              : context.tr('notice_marked_read'),
        ),
        action: SnackBarAction(
          label: actionText,
          onPressed: notifier.undoSwipe,
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showDebugDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('assessment_debug_controls')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(dialogContext.tr('debug_fail_next_load')),
              onTap: () {
                ref.read(debugFailureControllerProvider).enableFailNextLoad();
                Navigator.pop(dialogContext);
              },
            ),
            ListTile(
              title: Text(dialogContext.tr('debug_fail_next_save')),
              onTap: () {
                ref.read(debugFailureControllerProvider).enableFailNextSave();
                Navigator.pop(dialogContext);
              },
            ),
            ListTile(
              title: Text(dialogContext.tr('debug_reload_slow')),
              onTap: () {
                Navigator.pop(dialogContext);
                ref.read(noticeControllerProvider.notifier).refresh();
              },
            ),
            ListTile(
              title: Text(dialogContext.tr('debug_show_empty')),
              onTap: () {
                Navigator.pop(dialogContext);
                ref
                    .read(noticeControllerProvider.notifier)
                    .setEmptyForVerification();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('language')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(context.tr('english')),
              leading: const Text('🇬🇧'),
              onTap: () {
                context.setLocale(const Locale('en'));
                Navigator.pop(dialogContext);
              },
            ),
            ListTile(
              title: Text(context.tr('bangla')),
              leading: const Text('🇧🇩'),
              onTap: () {
                context.setLocale(const Locale('bn'));
                Navigator.pop(dialogContext);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ScrollableFeedbackView extends StatelessWidget {
  const _ScrollableFeedbackView({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [SizedBox(height: constraints.maxHeight, child: child)],
      ),
    );
  }
}

/// Loading view with skeleton cards matching the final card layout.
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      itemCount: 4,
      itemBuilder: (context, index) => const NoticeSkeleton(),
    );
  }
}

/// The notices list view.
class _NoticesListView extends ConsumerWidget {
  const _NoticesListView({required this.state, required this.notifier});

  final NoticeState state;
  final NoticeController notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = state.visibleNotices;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header: All / Unread filter chips + unread count badge.
        Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NoticeFilters(
                filter: state.selectedFilter,
                category: state.selectedCategory,
                onFilterChanged: notifier.setFilter,
                onCategoryChanged: notifier.setCategory,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  UnreadCountBadge(count: state.unreadCount),
                  if (state.isSavingAll)
                    const CircularProgressIndicator(strokeWidth: 2),
                ],
              ),
            ],
          ),
        ),
        // List of cards.
        Expanded(
          child: visible.isEmpty
              ? _ScrollableFeedbackView(
                  child: NoticesEmptyState(
                    filter: state.selectedFilter,
                    category: state.selectedCategory,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pagePadding,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final notice = visible[index];
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.itemGap,
                      ),
                      child: NoticeCard(
                        notice: notice,
                        isExpanded: state.expandedNoticeId == notice.id,
                        onTap: () {
                          notifier.toggleExpand(notice.id);
                          if (!notice.isRead) {
                            notifier.markNoticeRead(notice.id);
                          }
                        },
                        onMarkRead: () => notifier.swipeMarkRead(notice.id),
                        onMarkUnread: () =>
                            notifier.markNoticeUnread(notice.id),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
