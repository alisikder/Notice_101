import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';

/// All / Unread filter chips plus category filter chips, all in a single row.
///
/// Chips are toggleable: clicking an already-selected chip deselects it.
class NoticeFilters extends StatelessWidget {
  const NoticeFilters({
    super.key,
    required this.filter,
    required this.onFilterChanged,
    this.category,
    this.onCategoryChanged,
  });

  /// Current filter. Null means no filter (show all).
  /// Current filter. Null means no filter (show all).
  final NoticeFilter? filter;
  final void Function(NoticeFilter) onFilterChanged;
  final String? category;
  final void Function(String?)? onCategoryChanged;

  /// Category labels keyed by category id.
  static const Map<String, String> _categories = {
    'classes': 'category_classes',
    'general': 'category_general',
    'exams': 'category_exams',
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final allSelected = filter != NoticeFilter.unread;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        // All / Unread filter chips.
        FilterChip(
          label: Text(
            context.tr('filter_all'),
            style: TextStyle(
              color: allSelected ? colors.onPrimary : colors.onSurface,
            ),
          ),
          selected: allSelected,
          onSelected: (_) => onFilterChanged(NoticeFilter.all),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilterChip(
          label: Text(
            context.tr('filter_unread'),
            style: TextStyle(
              color: filter == NoticeFilter.unread
                  ? colors.onPrimary
                  : colors.onSurface,
            ),
          ),
          selected: filter == NoticeFilter.unread,
          onSelected: (_) => onFilterChanged(NoticeFilter.unread),
        ),
        // Category filter chips (bonus).
        ..._categories.entries.map((entry) {
          final id = entry.key;
          final label = context.tr(entry.value);
          final isSelected = category == id;
          return FilterChip(
            label: Text(
              label,
              style: TextStyle(
                color: isSelected ? colors.onPrimary : colors.onSurface,
              ),
            ),
            selected: isSelected,
            onSelected: onCategoryChanged == null
                ? null
                : (_) => onCategoryChanged!(isSelected ? null : id),
          );
        }),
      ],
    );
  }
}
