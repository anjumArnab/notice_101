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

    final filters = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _FilterTab(
          label: context.tr('filterAll'),
          selected: status is NoticeFilterAll,
          onTap: onSelectAll,
        ),
        SizedBox(width: spacing.sm),
        _FilterTab(
          label: context.tr('filterUnread'),
          count: unreadCount,
          selected: status is NoticeFilterUnread,
          onTap: onSelectUnread,
        ),
      ],
    );

    final markAll = TextButton.icon(
      onPressed: unreadCount == 0 || markingAll ? null : onMarkAllRead,
      icon: const Icon(Icons.done_all_rounded, size: 18),
      label: Text(context.tr('markAllRead'), overflow: TextOverflow.ellipsis),
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: spacing.sm),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: theme.textTheme.labelMedium,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.tr('noticesSubtitle'),
          style: theme.textTheme.bodyMedium?.copyWith(color: palette.mutedText),
        ),
        SizedBox(height: spacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 380) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  filters,
                  Align(alignment: Alignment.centerRight, child: markAll),
                ],
              );
            }
            return Row(children: <Widget>[filters, const Spacer(), markAll]);
          },
        ),
        SizedBox(height: spacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final option in NoticeCategory.values) ...<Widget>[
                _CategoryChip(
                  category: option,
                  selected: category == option,
                  onTap: () => onCategoryToggled(option),
                ),
                if (option != NoticeCategory.values.last)
                  SizedBox(width: spacing.sm),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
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
    final radius = BorderRadius.circular(spacing.radiusLg);

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.sm,
            ),
            decoration: BoxDecoration(
              color: selected ? scheme.primary : palette.cardSurface,
              borderRadius: radius,
              border: Border.all(
                color: selected ? scheme.primary : palette.cardBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
                if (count != null && count! > 0) ...<Widget>[
                  SizedBox(width: spacing.xs + 2),
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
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
                        color: selected
                            ? scheme.onPrimary
                            : palette.unreadAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final NoticeCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(
        category.icon,
        size: 16,
        color: selected ? scheme.onPrimary : category.accent(scheme, palette),
      ),
      label: Text(context.tr(category.labelKey)),
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: selected ? scheme.onPrimary : scheme.onSurface,
      ),
      showCheckmark: false,
    );
  }
}
