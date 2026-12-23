import 'package:flutter/material.dart';

import '../../../../../core/widgets/ink_canvas.dart';

/// Drawing surface that shows [glyph] faintly over a centre cross, for the user
/// to trace. Stroke points are owned by the parent (so it can clear them on
/// "Next") and run from 0 to 1.
class TracingCanvas extends StatelessWidget {
  const TracingCanvas({
    super.key,
    required this.glyph,
    required this.strokes,
    required this.onStrokeStart,
    required this.onStrokePoint,
  });

  final String glyph;

  /// Completed + in-progress strokes.
  final List<List<Offset>> strokes;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokePoint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkCanvas(
      guide: _GuidePainter(
        glyph: glyph,
        guideColor: scheme.onSurface.withValues(alpha: 0.12),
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
    required this.glyph,
    required this.guideColor,
    required this.gridColor,
  });

  final String glyph;
  final Color guideColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Dashed-ish center guides (helps with proportions).
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      gridPaint,
    );

    // The faint character guide, centered. The locale picks Japanese glyph
    // forms for characters that Chinese fonts draw differently.
    final tp = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontSize: size.height * 0.7,
          color: guideColor,
          locale: const Locale('ja'),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );
  }

  @override
  bool shouldRepaint(_GuidePainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.guideColor != guideColor ||
      oldDelegate.gridColor != gridColor;
}
