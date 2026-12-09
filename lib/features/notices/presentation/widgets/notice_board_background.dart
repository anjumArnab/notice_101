import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/theme_context.dart';

class NoticeBoardBackground extends StatelessWidget {
  const NoticeBoardBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final dots = context.palette.cardBorder.withValues(alpha: 0.42);

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _DotGridPainter(dotColor: dots),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({required this.dotColor});

  final Color dotColor;

  static const double _step = 24;
  static const double _radius = 1.1;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor;
    for (var x = _step / 2; x < size.width; x += _step) {
      for (var y = _step / 2; y < size.height; y += _step) {
        canvas.drawCircle(Offset(x, y), _radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor;
}
