import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/theme_context.dart';

class NoticeSwipeBackground extends StatelessWidget {
  const NoticeSwipeBackground({
    required this.label,
    required this.icon,
    required this.color,
    required this.alignment,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelLarge
        ?.copyWith(color: color);
    final spacing = context.spacing;
    final isLeft = alignment == Alignment.centerLeft;

    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: spacing.xl),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!isLeft) Text(label, style: textStyle),
          if (!isLeft) SizedBox(width: spacing.sm),
          Icon(icon, color: color, size: 20),
          if (isLeft) SizedBox(width: spacing.sm),
          if (isLeft) Text(label, style: textStyle),
        ],
      ),
    );
  }
}
