import 'dart:ui';

/// Paints [strokes], whose points run from 0 to 1, as the faint model of a
/// character. One path for all of them, so crossings are not darker.
void paintStrokeGuide(
  Canvas canvas,
  Size size,
  List<List<Offset>> strokes,
  Color color,
) {
  final path = Path();
  for (final stroke in strokes) {
    path.addPolygon([
      for (final p in stroke) p.scale(size.width, size.height),
    ], false);
  }
  canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke,
  );
}
