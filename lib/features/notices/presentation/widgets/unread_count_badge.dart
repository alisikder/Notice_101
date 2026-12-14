import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_spacing.dart';

/// Unread count badge displayed in the header.
class UnreadCountBadge extends StatelessWidget {
  const UnreadCountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: count > 0
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(
          color: count > 0 ? colors.primary : colors.outlineVariant,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count > 0)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
            ),
          if (count > 0) const SizedBox(width: AppSpacing.xs),
          Text(
            count == 0
                ? context.tr('all_caught_up')
                : '$count ${context.tr('unread_count')}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: count > 0 ? colors.onPrimaryContainer : colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
