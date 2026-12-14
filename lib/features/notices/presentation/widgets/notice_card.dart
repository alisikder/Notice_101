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
class NoticeCard extends StatefulWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    required this.onMarkRead,
    required this.onMarkUnread,
  });

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onMarkRead;
  final VoidCallback onMarkUnread;

  @override
  State<NoticeCard> createState() => _NoticeCardState();
}

class _NoticeCardState extends State<NoticeCard> {
  double _dragX = 0.0;

  IconData _iconForCategory(BuildContext context) {
    switch (widget.notice.category) {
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
    switch (widget.notice.category) {
      case 'classes':
        return context.tr('category_classes');
      case 'general':
        return context.tr('category_general');
      case 'exams':
        return context.tr('category_exams');
      default:
        return widget.notice.category;
    }
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragX += details.primaryDelta!;
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    // Threshold for triggering swipe action
    if (_dragX > 60) {
      // Swiped right - mark as read
      widget.onMarkRead();
    } else if (_dragX < -60) {
      // Swiped left - mark as unread
      widget.onMarkUnread();
    }

    // Animate back to center
    setState(() {
      _dragX = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRead = widget.notice.isRead;
    final locale = context.locale.languageCode;
    final theme = Theme.of(context);
    final surface = isRead
        ? theme.colorScheme.surface
        : AppColors.primary.withValues(alpha: 0.04);

    return GestureDetector(
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalDragEnd,
      child: Transform.translate(
        offset: Offset(_dragX, 0),
        child: Card(
          color: surface,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            child: Stack(
              children: [
                // Swipe action backgrounds
                if (_dragX > 30)
                  Positioned.fill(
                    child: Container(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: AppSpacing.md),
                      color: AppColors.primary,
                      child: const Icon(
                        Icons.mark_email_read,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                if (_dragX < -30)
                  Positioned.fill(
                    child: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: AppSpacing.md),
                      color: AppColors.errorRed,
                      child: const Icon(
                        Icons.mark_email_unread,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                // Card content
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
                                  ? theme.colorScheme.surfaceContainerHighest
                                  : theme.colorScheme.primaryContainer,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            child: Icon(
                              _iconForCategory(context),
                              color: isRead
                                  ? theme.colorScheme.onSurfaceVariant
                                  : theme.colorScheme.primary,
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
                                            ? theme
                                                  .colorScheme
                                                  .surfaceContainerHighest
                                            : theme
                                                  .colorScheme
                                                  .primaryContainer,
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        _categoryLabel(context),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: isRead
                                              ? theme
                                                    .colorScheme
                                                    .onSurfaceVariant
                                              : theme
                                                    .colorScheme
                                                    .onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      widget.notice.publishedAt,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: theme.colorScheme.onSurface,
                                            fontSize: 12,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                // Title — stronger weight when unread.
                                Text(
                                  widget.notice.titleForLocale(locale),
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: isRead
                                        ? FontWeight.w500
                                        : FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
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
                                  decoration: BoxDecoration(
                                    color: AppColors.unreadIndicator,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  context.tr('unread_label'),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Divider between header and body when expanded.
                      if (widget.isExpanded) const Divider(height: 1),
                      // Expanded body.
                      if (widget.isExpanded)
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                widget.notice.bodyForLocale(locale),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  height: 1.5,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              // Attachment chip when notice has a link (bonus).
                              if (widget.notice.link != null &&
                                  widget.notice.link!.isNotEmpty)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.attachment,
                                      size: 16,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      context.tr('attachment'),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: theme.colorScheme.primary,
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
                                      decoration: BoxDecoration(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      context.tr('read_label'),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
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
      ),
    );
  }
}
