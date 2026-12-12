import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_colors.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';

/// General empty state UI.
class NoticesEmptyState extends StatelessWidget {
  const NoticesEmptyState({super.key, required this.filter});

  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) {
    final isUnreadEmpty = filter == NoticeFilter.unread;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUnreadEmpty ? Icons.check_circle : Icons.inbox_outlined,
              size: 80,
              color: AppColors.subtitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              isUnreadEmpty
                  ? context.tr('all_caught_up')
                  : context.tr('no_notices'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              isUnreadEmpty
                  ? context.tr('all_caught_up_subtitle')
                  : context.tr('no_notices_subtitle'),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.subtitle),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
