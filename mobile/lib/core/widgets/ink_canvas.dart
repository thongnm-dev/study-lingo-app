import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Square drawing surface for handwriting. Points are reported from 0 to 1 so
/// a drawing keeps its shape when the canvas is resized. [guide] is painted
/// under the ink.
///
/// Reads raw pointers instead of pan gestures: a pan starts only after the
/// finger has moved some distance, which would drop dots and cut the start off
/// every stroke. Only the first finger draws, so a resting palm is ignored.
class InkCanvas extends StatefulWidget {
  const InkCanvas({
    super.key,
    required this.guide,
    required this.strokes,
    required this.onStrokeStart,
    required this.onStrokePoint,
    this.onStrokeEnd,
  });

  final CustomPainter guide;
  final List<List<Offset>> strokes;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokePoint;

  /// The finger was lifted.
  final VoidCallback? onStrokeEnd;

  @override
  State<InkCanvas> createState() => _InkCanvasState();
}

class _InkCanvasState extends State<InkCanvas> {
  int? _pointer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AspectRatio(
      aspectRatio: 1,
      child: Card(
        // The theme's uneven card margin would make the canvas non-square.
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: theme.colorScheme.surfaceContainerHighest,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.maxWidth;
            return RawGestureDetector(
              // Keeps the back swipe and scrolling from stealing a stroke.
              gestures: {
                EagerGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      EagerGestureRecognizer
                    >(EagerGestureRecognizer.new, (_) {}),
              },
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (e) {
                  if (_pointer != null) return;
                  _pointer = e.pointer;
                  widget.onStrokeStart(e.localPosition / side);
                },
                onPointerMove: (e) {
                  if (e.pointer != _pointer) return;
                  widget.onStrokePoint(e.localPosition / side);
                },
                onPointerUp: _release,
                onPointerCancel: _release,
                child: CustomPaint(
                  painter: widget.guide,
                  foregroundPainter: _InkPainter(
                    strokes: widget.strokes,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  size: Size.infinite,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _release(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    widget.onStrokeEnd?.call();
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter({required this.strokes, required this.color});

  final List<List<Offset>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = color
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final dot = Paint()..color = color;
    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first * size.width, ink.strokeWidth / 2, dot);
        continue;
      }
      canvas.drawPath(
        Path()..addPolygon([for (final p in stroke) p * size.width], false),
        ink,
      );
    }
  }

  // The parent mutates the stroke list in place, so always repaint.
  @override
  bool shouldRepaint(_InkPainter oldDelegate) => true;
}
