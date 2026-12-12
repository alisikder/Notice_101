import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_colors.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';

/// Reusable notice card with in-place expansion.
///
/// Unread is indicated by more than colour alone: a leading dot, a "New"
/// label, and stronger title weight. Tapping expands the card in place
/// and triggers optimistic mark-read.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    required this.onMarkRead,
  });

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onMarkRead;

  @override
  Widget build(BuildContext context) {
    final isRead = notice.isRead;
    final locale = context.locale.languageCode;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: category, time, unread cue.
            Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Category chip.
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: isRead
                              ? AppColors.paleCyan.withValues(alpha: 0.6)
                              : AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                          border: Border.all(
                            color: isRead
                                ? AppColors.divider
                                : AppColors.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          _categoryLabel(context),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isRead
                                ? AppColors.subtitle
                                : AppColors.primary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Publication time.
                      Text(
                        notice.publishedAt,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.subtitle, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Unread cue: dot + "New" label (not colour alone).
                  if (!isRead)
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.unreadIndicator,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          context.tr('unread_label'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  // Title — stronger weight when unread.
                  Text(
                    notice.titleForLocale(locale),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                      color: isRead ? AppColors.subtitle : AppColors.darkText,
                    ),
                  ),
                ],
              ),
            ),
            // Divider between header and body when expanded.
            if (isExpanded) const Divider(height: 1),
            // Expanded body.
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      notice.bodyForLocale(locale),
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(height: 1.5, color: AppColors.darkText),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Read label when expanded and read.
                    if (isRead)
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.subtitle,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            context.tr('read_label'),
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.subtitle,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(BuildContext context) {
    switch (notice.category) {
      case 'classes':
        return context.tr('category_classes');
      case 'general':
        return context.tr('category_general');
      case 'exams':
        return context.tr('category_exams');
      default:
        return notice.category;
    }
  }
}
