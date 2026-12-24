import 'package:flutter/material.dart';

import '../../../../../core/widgets/ink_canvas.dart';
import 'stroke_guide.dart';

/// Drawing surface that shows the character faintly over a centre cross, for
/// the user to trace. The guide comes from [template] when there is stroke
/// data, so it is exactly what the check compares with, and from the font
/// otherwise. Stroke points are owned by the parent (so it can clear them on
/// "Next") and run from 0 to 1.
class TracingCanvas extends StatelessWidget {
  const TracingCanvas({
    super.key,
    required this.glyph,
    required this.template,
    required this.strokes,
    required this.onStrokeStart,
    required this.onStrokePoint,
  });

  final String glyph;
  final List<List<Offset>>? template;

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
        template: template,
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
    required this.template,
    required this.guideColor,
    required this.gridColor,
  });

  final String glyph;
  final List<List<Offset>>? template;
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

    if (template case final template?) {
      paintStrokeGuide(canvas, size, template, guideColor);
      return;
    }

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
      oldDelegate.template != template ||
      oldDelegate.guideColor != guideColor ||
      oldDelegate.gridColor != gridColor;
}
