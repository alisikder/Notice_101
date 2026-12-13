import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';

/// All / Unread filter chips plus optional category filter chips.
class NoticeFilters extends StatelessWidget {
  const NoticeFilters({
    super.key,
    required this.filter,
    required this.onFilterChanged,
    this.category,
    this.onCategoryChanged,
  });

  final NoticeFilter filter;
  final void Function(NoticeFilter) onFilterChanged;
  final String? category;
  final void Function(String?)? onCategoryChanged;

  /// Category labels keyed by category id.
  static const Map<String, String> _categories = {
    'classes': 'classes',
    'general': 'general',
    'exams': 'exams',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // All / Unread filter chips.
        Row(
          children: [
            FilterChip(
              label: Text(context.tr('filter_all')),
              selected: filter == NoticeFilter.all,
              onSelected: (_) => onFilterChanged(NoticeFilter.all),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilterChip(
              label: Text(context.tr('filter_unread')),
              selected: filter == NoticeFilter.unread,
              onSelected: (_) => onFilterChanged(NoticeFilter.unread),
            ),
          ],
        ),
        // Optional category filter chips (bonus).
        if (onCategoryChanged != null) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: category == null || category!.isEmpty,
                onSelected: (_) => onCategoryChanged!(null),
              ),
              ..._categories.entries.map((entry) {
                final id = entry.key;
                final label = context.tr(entry.value);
                return FilterChip(
                  label: Text(label),
                  selected: category == id,
                  onSelected: (_) => onCategoryChanged!(id),
                );
              }),
            ],
          ),
        ],
      ],
    );
  }
}
