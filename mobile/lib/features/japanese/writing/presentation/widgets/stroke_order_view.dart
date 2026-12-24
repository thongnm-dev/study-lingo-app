import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../core/constants/app_icons.dart';
import '../../../../../l10n/app_localizations.dart';
import 'stroke_guide.dart';

/// Animates [strokes] (normalized 0..1 polylines) one after another over a
/// faint model of the whole character, numbering each stroke at its start
/// point, to demonstrate stroke order/direction.
/// Auto-plays on build and on the replay button.
class StrokeOrderView extends StatefulWidget {
  const StrokeOrderView({super.key, required this.strokes});

  final List<List<Offset>> strokes;

  @override
  State<StrokeOrderView> createState() => _StrokeOrderViewState();
}

class _StrokeOrderViewState extends State<StrokeOrderView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 700 * widget.strokes.length),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replay() => _controller.forward(from: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    // Leaves room for the text and button below on a phone held sideways.
    final side = min(360.0, MediaQuery.sizeOf(context).height * 0.5);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: side),
          child: AspectRatio(
            aspectRatio: 1,
            child: Card(
              clipBehavior: Clip.antiAlias,
              color: theme.colorScheme.surfaceContainerHighest,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _StrokeOrderPainter(
                    strokes: widget.strokes,
                    progress: _controller.value,
                    guideColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.10,
                    ),
                    inkColor: theme.colorScheme.onPrimaryContainer,
                    numberColor: theme.colorScheme.error,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.writingStrokeCount(widget.strokes.length),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton.icon(
          onPressed: _replay,
          icon: const Icon(AppIcons.replay),
          label: Text(l10n.writingReplay),
        ),
      ],
    );
  }
}

class _StrokeOrderPainter extends CustomPainter {
  _StrokeOrderPainter({
    required this.strokes,
    required this.progress,
    required this.guideColor,
    required this.inkColor,
    required this.numberColor,
  });

  final List<List<Offset>> strokes;
  final double progress; // 0..1 across all strokes
  final Color guideColor;
  final Color inkColor;
  final Color numberColor;

  @override
  void paint(Canvas canvas, Size size) {
    paintStrokeGuide(canvas, size, strokes, guideColor);

    final inkPaint = Paint()
      ..color = inkColor
      ..strokeWidth = size.width * 0.03
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final scaled = progress * strokes.length;
    Offset toPx(Offset n) => Offset(n.dx * size.width, n.dy * size.height);

    final numbers = <Offset>[];
    for (var i = 0; i < strokes.length; i++) {
      final points = strokes[i].map(toPx).toList();
      final reveal = (scaled - i).clamp(0.0, 1.0);
      if (reveal <= 0) break;
      _drawPartialPolyline(canvas, points, reveal, inkPaint);
      numbers.add(_numberCenter(points, size, numbers));
    }
    for (final (i, center) in numbers.indexed) {
      _drawNumber(canvas, center, i + 1);
    }
  }

  /// A spot just before the start of a stroke, clear of earlier numbers and,
  /// where possible, of every stroke. Turns around the start to find it.
  Offset _numberCenter(List<Offset> points, Size size, List<Offset> taken) {
    const gap = 18.0;
    final start = points.first;
    final ahead = points.firstWhere(
      (p) => (p - start).distance > size.width * 0.06,
      orElse: () => points.last,
    );
    final back = (start - ahead).direction;
    Offset at(double turn) => start + Offset.fromDirection(back + turn, gap);
    bool isFree(Offset p) =>
        p.dx > 8 &&
        p.dy > 8 &&
        p.dx < size.width - 8 &&
        p.dy < size.height - 8 &&
        taken.every((t) => (t - p).distance > gap);
    final free = [
      for (final turn in const [0, 45, -45, 90, -90, 135, -135])
        at(turn * pi / 180),
    ].where(isFree).toList();
    if (free.isEmpty) return at(0);
    return free.firstWhere(
      (p) => _strokeDistance(p, size) > 12,
      orElse: () => free.first,
    );
  }

  /// Distance from [p] to the nearest stroke of the character.
  double _strokeDistance(Offset p, Size size) {
    var nearest = double.infinity;
    for (final stroke in strokes) {
      for (var i = 1; i < stroke.length; i++) {
        final a = stroke[i - 1].scale(size.width, size.height);
        final ab = stroke[i].scale(size.width, size.height) - a;
        final ap = p - a;
        final t = ab.distanceSquared == 0
            ? 0.0
            : ((ap.dx * ab.dx + ap.dy * ab.dy) / ab.distanceSquared).clamp(
                0.0,
                1.0,
              );
        nearest = min(nearest, (ap - ab * t).distance);
      }
    }
    return nearest;
  }

  void _drawPartialPolyline(
    Canvas canvas,
    List<Offset> points,
    double fraction,
    Paint paint,
  ) {
    if (points.length < 2) {
      canvas.drawCircle(points.first, paint.strokeWidth / 2, paint);
      return;
    }
    // Total length, then draw up to fraction * total.
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += (points[i] - points[i - 1]).distance;
    }
    final target = total * fraction;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    var covered = 0.0;
    for (var i = 1; i < points.length; i++) {
      final seg = (points[i] - points[i - 1]).distance;
      if (covered + seg <= target) {
        path.lineTo(points[i].dx, points[i].dy);
        covered += seg;
      } else {
        final remain = (target - covered) / seg;
        final p = Offset.lerp(points[i - 1], points[i], remain)!;
        path.lineTo(p.dx, p.dy);
        break;
      }
    }
    canvas.drawPath(path, paint);
  }

  void _drawNumber(Canvas canvas, Offset center, int number) {
    final tp = TextPainter(
      text: TextSpan(
        text: '$number',
        style: TextStyle(
          color: numberColor,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_StrokeOrderPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.strokes != strokes;
}
