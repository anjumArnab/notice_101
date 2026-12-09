import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/theme_context.dart';

class NoticeListSkeleton extends StatefulWidget {
  const NoticeListSkeleton({this.cardCount = 5, super.key});

  final int cardCount;

  @override
  State<NoticeListSkeleton> createState() => _NoticeListSkeletonState();
}

class _NoticeListSkeletonState extends State<NoticeListSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final opacity = Tween<double>(
      begin: 0.45,
      end: 0.9,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    return Semantics(
      label: context.tr('loading'),
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: opacity,
          builder: (context, _) {
            return Column(
              children: <Widget>[
                for (
                  var index = 0;
                  index < widget.cardCount;
                  index++
                ) ...<Widget>[
                  _SkeletonCard(opacity: opacity.value),
                  if (index != widget.cardCount - 1)
                    SizedBox(height: spacing.md),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.opacity});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final spacing = context.spacing;
    final base = palette.cardBorder.withValues(alpha: opacity);

    Widget bar(double widthFactor, double height) {
      return FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: widthFactor,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(spacing.radiusSm),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(spacing.lg),
      decoration: BoxDecoration(
        color: palette.cardSurface,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          bar(0.24, 10),
          SizedBox(height: spacing.md),
          bar(0.72, 16),
          SizedBox(height: spacing.sm),
          bar(0.52, 16),
          SizedBox(height: spacing.md),
          bar(0.94, 10),
          SizedBox(height: spacing.xs),
          bar(0.66, 10),
        ],
      ),
    );
  }
}
