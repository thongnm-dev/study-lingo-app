import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../core/stroke/geometry.dart';

List<List<Offset>> strokeOffsets(List<Stroke> strokes) => [
  for (final s in strokes) [for (final p in s) Offset(p.x, p.y)],
];

/// The parts a character is drawn from, over a center cross. Points run from
/// 0 to 1.
class CharacterPainter extends CustomPainter {
  CharacterPainter({
    required ColorScheme scheme,
    this.grid = true,
    this.ghost = const [],
    this.numbered = false,
    this.ink = const [],
    this.shown = double.infinity,
    this.focus,
    this.hint,
    super.repaint,
  }) : _grid = scheme.outlineVariant,
       _ghost = scheme.onSurface.withValues(alpha: 0.12),
       _ink = scheme.onSurface,
       _accent = scheme.onPrimaryContainer,
       _error = scheme.error;

  final bool grid;

  /// The faint model, with the stroke numbers when [numbered].
  final List<List<Offset>> ghost;
  final bool numbered;

  final List<List<Offset>> ink;

  /// How many strokes of [ink] are drawn. The fraction is a part of a stroke.
  final double shown;

  /// Index of the [ink] stroke that stands out.
  final int? focus;

  /// The next stroke, to follow.
  final List<Offset>? hint;

  final Color _grid;
  final Color _ghost;
  final Color _ink;
  final Color _accent;
  final Color _error;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width;
    if (grid) {
      final line = Paint()
        ..color = _grid
        ..strokeWidth = 1;
      canvas.drawLine(Offset(side / 2, 0), Offset(side / 2, side), line);
      canvas.drawLine(Offset(0, side / 2), Offset(side, side / 2), line);
    }
    Paint pen(Color color) => Paint()
      ..color = color
      ..strokeWidth = side * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    // One path for all of them, so crossings are not darker.
    final faint = Path();
    for (final stroke in ghost) {
      faint.addPath(_path(stroke, side), Offset.zero);
    }
    canvas.drawPath(faint, pen(_ghost));
    if (hint case final hint?) {
      canvas.drawPath(_path(hint, side), pen(_accent.withValues(alpha: 0.45)));
    }
    for (final (i, stroke) in ink.indexed) {
      final part = shown - i;
      if (part <= 0) break;
      final path = _path(stroke, side);
      final color = i == focus
          ? _error
          : part < 1
          ? _accent
          : _ink;
      if (part >= 1) {
        canvas.drawPath(path, pen(color));
      } else {
        for (final m in path.computeMetrics()) {
          canvas.drawPath(m.extractPath(0, m.length * part), pen(color));
        }
      }
    }
    if (numbered) _drawNumbers(canvas, side);
  }

  static Path _path(List<Offset> stroke, double side) =>
      Path()..addPolygon([for (final p in stroke) p * side], false);

  void _drawNumbers(Canvas canvas, double side) {
    final taken = <Offset>[];
    for (final (i, stroke) in ghost.indexed) {
      final center = _numberCenter(
        [for (final p in stroke) p * side],
        side,
        [...taken],
      );
      taken.add(center);
      final text = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: TextStyle(
            color: _accent,
            fontSize: max(11, side * 0.05),
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    }
  }

  /// A spot just before the start of a stroke, clear of earlier numbers and,
  /// where possible, of every stroke. Turns around the start to find it.
  Offset _numberCenter(List<Offset> points, double side, List<Offset> taken) {
    final gap = max(14.0, side * 0.06);
    final start = points.first;
    final ahead = points.firstWhere(
      (p) => (p - start).distance > side * 0.06,
      orElse: () => points.last,
    );
    final back = (start - ahead).direction;
    Offset at(double turn) => start + Offset.fromDirection(back + turn, gap);
    final inside = Rect.fromLTWH(0, 0, side, side).deflate(8);
    final free =
        [
          for (final turn in const [0, 45, -45, 90, -90, 135, -135])
            at(turn * pi / 180),
        ].where((p) {
          return inside.contains(p) &&
              taken.every((t) => (t - p).distance > gap);
        }).toList();
    if (free.isEmpty) return at(0);
    return free.firstWhere(
      (p) => ghost.every(
        (s) => s.every((q) => (q * side - p).distance > side * 0.045),
      ),
      orElse: () => free.first,
    );
  }

  @override
  bool shouldRepaint(CharacterPainter old) =>
      old.grid != grid ||
      old.ghost != ghost ||
      old.numbered != numbered ||
      old.ink != ink ||
      old.shown != shown ||
      old.focus != focus ||
      old.hint != hint ||
      old._ink != _ink ||
      old._accent != _accent;
}

/// A character in a square frame.
class CharacterBox extends StatelessWidget {
  const CharacterBox({super.key, required this.label, required this.painter});

  /// Read out instead of the drawing.
  final String label;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: label,
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: CustomPaint(painter: painter),
        ),
      ),
    );
  }
}
