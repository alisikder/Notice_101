import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_colors.dart';
import 'package:notice101/app/theme/app_spacing.dart';

/// Skeleton loading placeholder matching the final card layout.
class NoticeSkeleton extends StatelessWidget {
  const NoticeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final skeletonColor = theme.brightness == Brightness.light
        ? AppColors.divider
        : AppColors.dividerDark;
    return Card(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category chip skeleton.
                Container(
                  width: 88,
                  height: 20,
                  decoration: BoxDecoration(
                    color: skeletonColor,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Title line skeleton.
                Container(
                  width: double.infinity,
                  height: 18,
                  decoration: BoxDecoration(
                    color: skeletonColor,
                    borderRadius: const BorderRadius.all(Radius.circular(9)),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Second line skeleton.
                Container(
                  width: 64,
                  height: 14,
                  decoration: BoxDecoration(
                    color: skeletonColor,
                    borderRadius: const BorderRadius.all(Radius.circular(7)),
                  ),
                ),
              ],
            ),
          ),
          // Body line skeletons.
          Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 16,
                  decoration: BoxDecoration(
                    color: skeletonColor,
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  width: 72,
                  height: 14,
                  decoration: BoxDecoration(
                    color: skeletonColor,
                    borderRadius: const BorderRadius.all(Radius.circular(7)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
