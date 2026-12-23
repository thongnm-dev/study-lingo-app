import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../core/stroke/geometry.dart';
import '../../../../../core/widgets/ink_canvas.dart';

/// Drawing surface on a 米 grid, the usual practice grid for Chinese. The model
/// is drawn from the stroke data itself, so what the learner traces is exactly
/// what the scorer compares with.
class ChineseTracingCanvas extends StatelessWidget {
  const ChineseTracingCanvas({
    super.key,
    required this.template,
    required this.strokes,
    required this.onStrokeStart,
    required this.onStrokePoint,
  });

  final List<Stroke> template;
  final List<List<Offset>> strokes;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokePoint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkCanvas(
      guide: _GuidePainter(
        template: template,
        guideColor: scheme.outlineVariant,
        gridColor: scheme.outlineVariant,
      ),
      strokes: strokes,
      onStrokeStart: onStrokeStart,
      onStrokePoint: onStrokePoint,
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter({
    required this.template,
    required this.guideColor,
    required this.gridColor,
  });

  final List<Stroke> template;
  final Color guideColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    final w = size.width, h = size.height;
    for (final (a, b) in [
      (Offset(w / 2, 0), Offset(w / 2, h)),
      (Offset(0, h / 2), Offset(w, h / 2)),
      (Offset.zero, Offset(w, h)),
      (Offset(w, 0), Offset(0, h)),
    ]) {
      _dashedLine(canvas, a, b, grid);
    }

    final model = Paint()
      ..color = guideColor
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in template) {
      canvas.drawPath(
        Path()..addPolygon([
          for (final p in stroke) Offset(p.x * w, p.y * h),
        ], false),
        model,
      );
    }
  }

  void _dashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 6.0;
    final length = (b - a).distance;
    final step = (b - a) / length;
    for (var d = 0.0; d < length; d += dash * 2) {
      canvas.drawLine(a + step * d, a + step * min(d + dash, length), paint);
    }
  }

  @override
  bool shouldRepaint(_GuidePainter oldDelegate) =>
      oldDelegate.template != template ||
      oldDelegate.guideColor != guideColor ||
      oldDelegate.gridColor != gridColor;
}
