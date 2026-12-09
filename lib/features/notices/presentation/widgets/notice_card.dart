import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/theme_context.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_category_style.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.expanded,
    required this.onTap,
    required this.onToggleRead,
    super.key,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final spacing = context.spacing;
    final isBangla = context.locale.languageCode == 'bn';
    final isUnread = notice.isUnread;
    final radius = BorderRadius.circular(spacing.radiusMd);

    final title = isBangla ? notice.titleBn : notice.titleEn;
    final body = isBangla ? notice.bodyBn : notice.bodyEn;
    final category = context.tr(notice.category.labelKey);
    final time = TimeOfDay(
      hour: notice.publishedAt.hour,
      minute: notice.publishedAt.minute,
    ).format(context);

    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label: '$title, $category',
      child: Material(
        color: isUnread ? palette.unreadSurface : palette.cardSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: <Widget>[
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: isUnread ? 4 : 0,
                  color: palette.unreadAccent,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.lg,
                  spacing.md + 2,
                  spacing.lg,
                  spacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: notice.category.accent(scheme, palette),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: spacing.xs),
                        Expanded(
                          child: Text(
                            category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.mutedText,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        if (isUnread) ...<Widget>[
                          const _NewBadge(),
                          SizedBox(width: spacing.sm),
                        ],
                        Text(
                          time,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.mutedText,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        AnimatedRotation(
                          turns: expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            Icons.expand_more_rounded,
                            size: 20,
                            color: palette.mutedText,
                          ),
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SizedBox(height: spacing.xs),
                          Text(
                            body,
                            maxLines: expanded ? null : 2,
                            overflow: expanded
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.mutedText,
                            ),
                          ),
                          if (expanded) ...<Widget>[
                            SizedBox(height: spacing.md),
                            Row(
                              children: <Widget>[
                                if (notice.hasAttachment) ...<Widget>[
                                  const Flexible(child: _AttachmentChip()),
                                  SizedBox(width: spacing.sm),
                                ],
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: onToggleRead,
                                  icon: Icon(
                                    isUnread
                                        ? Icons.check_circle_outline
                                        : Icons.mark_email_unread_outlined,
                                    size: 17,
                                  ),
                                  label: Text(
                                    context.tr(
                                      isUnread ? 'markRead' : 'markUnread',
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: isUnread
                                        ? palette.unreadAccent
                                        : scheme.primary,
                                    textStyle: theme.textTheme.labelMedium,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: spacing.sm,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ],
                            ),
                          ],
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

class _NewBadge extends StatelessWidget {
  const _NewBadge();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final spacing = context.spacing;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing.sm, vertical: 1),
      decoration: BoxDecoration(
        color: palette.unreadAccent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(spacing.radiusLg),
      ),
      child: Text(
        context.tr('newBadge'),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: palette.unreadAccent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final spacing = context.spacing;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.sm,
        vertical: spacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(spacing.radiusSm),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.attach_file_rounded,
            size: 14,
            color: theme.colorScheme.primary,
          ),
          SizedBox(width: spacing.xs),
          Flexible(
            child: Text(
              context.tr('attachment'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: palette.unreadAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
