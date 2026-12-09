import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/theme_context.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/presentation/utils/notice_time_label.dart';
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
    final time = formatNoticeTime(context, notice.publishedAt);

    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label: '$title, $category',
      child: Material(
        color: palette.cardSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    _CategoryIconTile(category: notice.category),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  title,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              SizedBox(width: spacing.xs),
                              ExcludeSemantics(
                                child: AnimatedRotation(
                                  turns: expanded ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  child: Icon(
                                    Icons.expand_more_rounded,
                                    size: 20,
                                    color: palette.mutedText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: spacing.xs / 2),
                          Text(
                            '$time · $category',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.mutedText,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isUnread) ...<Widget>[
                      SizedBox(width: spacing.sm),
                      Text(
                        context.tr('newBadge'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: palette.unreadAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: expanded
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            SizedBox(height: spacing.md),
                            Text(
                              body,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: palette.mutedText,
                              ),
                            ),
                            if (notice.hasAttachment) ...<Widget>[
                              SizedBox(height: spacing.md),
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: _AttachmentChip(),
                              ),
                            ],
                            SizedBox(height: spacing.sm),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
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
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryIconTile extends StatelessWidget {
  const _CategoryIconTile({required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;

    return ExcludeSemantics(
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(spacing.radiusSm),
        ),
        child: Text(
          category.emoji,
          style: const TextStyle(fontSize: 22, height: 1),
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
