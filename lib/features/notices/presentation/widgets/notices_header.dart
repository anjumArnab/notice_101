import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/theme_context.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/value_objects/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_category_style.dart';

class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    required this.unreadCount,
    required this.status,
    required this.category,
    required this.markingAll,
    required this.onSelectAll,
    required this.onSelectUnread,
    required this.onCategoryToggled,
    required this.onMarkAllRead,
    super.key,
  });

  final int unreadCount;
  final NoticeFilter status;
  final NoticeCategory? category;
  final bool markingAll;
  final VoidCallback onSelectAll;
  final VoidCallback onSelectUnread;
  final ValueChanged<NoticeCategory> onCategoryToggled;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final spacing = context.spacing;

    final markAll = TextButton(
      onPressed: unreadCount == 0 || markingAll ? null : onMarkAllRead,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: spacing.sm),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: theme.textTheme.labelMedium,
      ),
      child: Text(context.tr('markAllRead'), overflow: TextOverflow.ellipsis),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.tr('noticesSubtitle'),
          style: theme.textTheme.bodyMedium?.copyWith(color: palette.mutedText),
        ),
        SizedBox(height: spacing.lg),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            _FilterChip(
              label: context.tr('filterAll'),
              selected: status is NoticeFilterAll,
              onTap: onSelectAll,
            ),
            _FilterChip(
              label: context.tr('filterUnread'),
              count: unreadCount,
              selected: status is NoticeFilterUnread,
              onTap: onSelectUnread,
            ),
            for (final option in NoticeCategory.values)
              _FilterChip(
                label: context.tr(option.labelKey),
                selected: category == option,
                onTap: () => onCategoryToggled(option),
              ),
          ],
        ),
        Align(alignment: Alignment.centerRight, child: markAll),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final spacing = context.spacing;

    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      side: BorderSide(color: selected ? scheme.primary : scheme.outline),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onPrimary : scheme.onSurface,
      ),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(label),
          if (count != null && count! > 0) ...<Widget>[
            SizedBox(width: spacing.xs + 2),
            Container(
              constraints: const BoxConstraints(minWidth: 20),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? scheme.onPrimary.withValues(alpha: 0.2)
                    : palette.unreadSurface,
                borderRadius: BorderRadius.circular(spacing.radiusLg),
              ),
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected ? scheme.onPrimary : palette.unreadAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
