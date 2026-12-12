import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';

/// All / Unread filter chips.
class NoticeFilters extends StatelessWidget {
  const NoticeFilters({
    super.key,
    required this.filter,
    required this.onFilterChanged,
  });

  final NoticeFilter filter;
  final void Function(NoticeFilter) onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}
