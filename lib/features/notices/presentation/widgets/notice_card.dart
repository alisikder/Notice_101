import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';

/// Reusable notice card with in-place expansion and swipe-to-toggle.
///
/// Unread is indicated by more than colour alone: a leading dot, a "New"
/// label, and stronger title weight. Read cards fade back visually.
/// Tapping expands the card in place and triggers optimistic mark-read.
/// Swiping toggles read/unread with undo.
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
  static const double _swipeThreshold = 60.0;
  static const double _maxDrag = 100.0;

  IconData _iconForCategory() {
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
    final delta = details.primaryDelta ?? 0.0;
    final isRead = widget.notice.isRead;
    setState(() {
      final next = _dragX + delta;
      // Only allow swipe in the direction that changes state.
      _dragX = isRead ? next.clamp(-_maxDrag, 0.0) : next.clamp(0.0, _maxDrag);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (_dragX > _swipeThreshold && !widget.notice.isRead) {
      widget.onMarkRead();
    } else if (_dragX < -_swipeThreshold && widget.notice.isRead) {
      widget.onMarkUnread();
    }

    setState(() {
      _dragX = 0.0;
    });
  }

  void _onHorizontalDragCancel() {
    setState(() {
      _dragX = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRead = widget.notice.isRead;
    final locale = context.locale.languageCode;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final surface = isRead
        ? colors.surface
        : colors.primary.withValues(alpha: 0.06);
    final titleColor = isRead ? colors.onSurfaceVariant : colors.onSurface;
    final title = widget.notice.titleForLocale(locale);
    final hasLink =
        widget.notice.link != null && widget.notice.link!.isNotEmpty;

    return Semantics(
      button: true,
      label: isRead ? title : '${context.tr('unread_label')}: $title',
      hint: widget.isExpanded ? context.tr('collapse') : context.tr('expand'),
      child: GestureDetector(
        onHorizontalDragUpdate: _onHorizontalDragUpdate,
        onHorizontalDragEnd: _onHorizontalDragEnd,
        onHorizontalDragCancel: _onHorizontalDragCancel,
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: Stack(
            children: [
              // Swipe action backgrounds revealed behind the sliding card.
              if (_dragX > 12)
                Positioned.fill(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: AppSpacing.lg),
                    color: colors.primary,
                    child: Icon(
                      Icons.mark_email_read,
                      color: colors.onPrimary,
                      size: 24,
                    ),
                  ),
                ),
              if (_dragX < -12)
                Positioned.fill(
                  child: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: AppSpacing.lg),
                    color: colors.error,
                    child: Icon(
                      Icons.mark_email_unread,
                      color: colors.onError,
                      size: 24,
                    ),
                  ),
                ),
              // Foreground sliding card.
              Transform.translate(
                offset: Offset(_dragX, 0),
                child: Card(
                  margin: EdgeInsets.zero,
                  color: surface,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    child: Padding(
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
                                      ? colors.surfaceContainerHighest
                                      : colors.primaryContainer,
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                ),
                                child: Icon(
                                  _iconForCategory(),
                                  color: isRead
                                      ? colors.onSurfaceVariant
                                      : colors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Category + publication time row.
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: AppSpacing.xs,
                                      runSpacing: AppSpacing.xs,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.sm,
                                            vertical: AppSpacing.xs / 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isRead
                                                ? colors.surfaceContainerHighest
                                                : colors.primaryContainer,
                                            borderRadius:
                                                const BorderRadius.all(
                                                  Radius.circular(12),
                                                ),
                                          ),
                                          child: Text(
                                            _categoryLabel(context),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: isRead
                                                  ? colors.onSurfaceVariant
                                                  : colors.onPrimaryContainer,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          widget.notice.publishedAt,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                                fontSize: 12,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    // Title — stronger weight & full contrast when unread; faded when read.
                                    Text(
                                      title,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: isRead
                                                ? FontWeight.w500
                                                : FontWeight.w700,
                                            color: titleColor,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              // Unread "New" badge (not colour alone — dot + label).
                              if (!isRead) ...[
                                const SizedBox(width: AppSpacing.sm),
                                Column(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: colors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      context.tr('unread_label'),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: colors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          if (widget.isExpanded) ...[
                            const SizedBox(height: AppSpacing.md),
                            const Divider(height: 1),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              widget.notice.bodyForLocale(locale),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.5,
                                color: colors.onSurface,
                              ),
                            ),
                            if (hasLink || isRead) ...[
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: AppSpacing.md,
                                runSpacing: AppSpacing.xs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (hasLink)
                                    Chip(
                                      avatar: Icon(
                                        Icons.attachment,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                      label: Text(
                                        context.tr('attachment'),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: colors.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  if (isRead)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: colors.onSurfaceVariant,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        Text(
                                          context.tr('read_label'),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
