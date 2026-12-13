import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_colors.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';

/// Reusable notice card with in-place expansion and swipe-to-toggle.
///
/// Unread is indicated by more than colour alone: a leading dot, a "New"
/// label, and stronger title weight. Tapping expands the card in place
/// and triggers optimistic mark-read. Swiping toggles read/unread with undo.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    required this.onMarkRead,
    required this.onSwipeToggle,
    required this.onUndoSwipe,
  });

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onMarkRead;
  final VoidCallback onSwipeToggle;
  final VoidCallback onUndoSwipe;

  IconData _iconForCategory(BuildContext context) {
    switch (notice.category) {
      case 'classes':
        return Icons.school;
      case 'general':
        return Icons.announcement;
      case 'exams':
        return Icons.event;
      default:
        return Icons.notes;
    }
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

  @override
  Widget build(BuildContext context) {
    final isRead = notice.isRead;
    final locale = context.locale.languageCode;
    final theme = Theme.of(context);
    final surface = isRead
        ? theme.colorScheme.surface
        : AppColors.primary.withValues(alpha: 0.04);

    return Dismissible(
      key: ValueKey('notice_${notice.id}'),
      onDismissed: (direction) {
        onSwipeToggle();
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: AppSpacing.md),
        color: AppColors.primary,
        child: const Icon(Icons.mark_email_read, color: Colors.white, size: 24),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.md),
        color: AppColors.errorRed,
        child: const Icon(
          Icons.mark_email_unread,
          color: Colors.white,
          size: 24,
        ),
      ),
      confirmDismiss: (direction) async {
        // Always confirm - the undo happens via snackbar
        return true;
      },
      child: Card(
        color: surface,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: icon + category/time + "New" badge.
              Padding(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Leading category icon.
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isRead
                                ? AppColors.divider
                                : AppColors.primary.withValues(alpha: 0.14),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(12),
                            ),
                          ),
                          child: Icon(
                            _iconForCategory(context),
                            color: isRead
                                ? AppColors.subtitle
                                : AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Category + publication time row.
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xs / 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isRead
                                          ? AppColors.divider
                                          : AppColors.primary.withValues(
                                              alpha: 0.12,
                                            ),
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      _categoryLabel(context),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    notice.publishedAt,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.subtitle,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              // Title — stronger weight when unread.
                              Text(
                                notice.titleForLocale(locale),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: isRead
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                  color: AppColors.darkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Unread "New" badge (not colour alone — dot + label).
                        if (!isRead)
                          Column(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.unreadIndicator,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                context.tr('unread_label'),
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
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
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.5,
                                color: AppColors.darkText,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            // Attachment chip when notice has a link (bonus).
                            if (notice.link != null && notice.link!.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.attachment,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  const Text(
                                    'Attachment',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            // Read label when expanded and read.
                            if (isRead)
                              Row(
                                mainAxisSize: MainAxisSize.min,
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
            ],
          ),
        ),
      ),
    );
  }
}
