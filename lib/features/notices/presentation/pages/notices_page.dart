import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/presentation/providers/notice_providers.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_filters.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_skeleton.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_empty_state.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_error_state.dart';
import 'package:notice101/features/notices/presentation/widgets/unread_count_badge.dart';

/// Single-screen notices page.
///
/// No detail route exists — notices expand in place on this same screen.
class NoticesPage extends ConsumerWidget {
  const NoticesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticeControllerProvider);
    final notifier = ref.read(noticeControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('app_title')),
        centerTitle: false,
        actions: [
          // Mark all read — disabled when nothing is unread or saving all.
          IconButton(
            icon: const Icon(Icons.mark_email_read),
            tooltip: context.tr('mark_all_read'),
            onPressed: state.isSavingAll || state.unreadCount == 0
                ? null
                : () => notifier.markAllNoticesRead(),
          ),
          const SizedBox(width: AppSpacing.xs),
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
              // Toggle theme mode.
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
        return NoticesErrorState(
          onRetry: () => notifier.load(),
          error: state.loadError,
        );
      case NoticeStatus.empty:
        return NoticesEmptyState(filter: state.selectedFilter);
      case NoticeStatus.data:
        if (state.notices.isEmpty) {
          return NoticesEmptyState(filter: state.selectedFilter);
        }
        return _NoticesListView(
          state: state,
          notifier: notifier,
        );
    }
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

/// Loading view with skeleton cards.
class _LoadingView extends ConsumerWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      itemCount: 6,
      itemBuilder: (_, __) => const NoticeSkeleton(),
    );
  }
}

/// The notices list view.
class _NoticesListView extends ConsumerWidget {
  _NoticesListView({required this.state, required this.notifier});

  final NoticeState state;
  final NoticeController notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = state.visibleNotices;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header: filter chips + unread count badge.
        Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NoticeFilters(
                filter: state.selectedFilter,
                onFilterChanged: notifier.setFilter,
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
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePadding,
            ),
            itemCount: visible.length,
            itemBuilder: (_, __) => const NoticeSkeleton(),
          ),
        ),
      ],
    );
  }
}