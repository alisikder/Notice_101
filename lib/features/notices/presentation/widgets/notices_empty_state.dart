import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';

/// General empty state UI.
class NoticesEmptyState extends StatelessWidget {
  const NoticesEmptyState({super.key, required this.filter, this.category});

  /// Current filter. Null means no filter (show all).
  final NoticeFilter? filter;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final isUnreadEmpty = filter == NoticeFilter.unread;
    final isCategoryEmpty = category?.isNotEmpty == true;
    final showAllCaughtUp = isUnreadEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showAllCaughtUp
                  ? Icons.check_circle
                  : (isCategoryEmpty ? Icons.category : Icons.inbox_outlined),
              size: 80,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              showAllCaughtUp
                  ? context.tr('all_caught_up')
                  : context.tr('no_notices'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              showAllCaughtUp
                  ? context.tr('all_caught_up_subtitle')
                  : context.tr('no_notices_subtitle'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
