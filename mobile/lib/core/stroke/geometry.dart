import 'dart:math';

/// A pen stroke as an ordered list of points, y pointing down.
typedef Stroke = List<Point<double>>;

double strokeLength(Stroke s) {
  var sum = 0.0;
  for (var i = 1; i < s.length; i++) {
    sum += s[i - 1].distanceTo(s[i]);
  }
  return sum;
}

Point<double> centroid(Stroke s) {
  var x = 0.0, y = 0.0;
  for (final p in s) {
    x += p.x;
    y += p.y;
  }
  return Point(x / s.length, y / s.length);
}

/// Bounding box of [points] as centre and size.
({double w, double h, double cx, double cy}) boundsOf(
  Iterable<Point<double>> points,
) {
  var x0 = double.infinity, y0 = double.infinity;
  var x1 = double.negativeInfinity, y1 = double.negativeInfinity;
  for (final p in points) {
    x0 = min(x0, p.x);
    y0 = min(y0, p.y);
    x1 = max(x1, p.x);
    y1 = max(y1, p.y);
  }
  return (w: x1 - x0, h: y1 - y0, cx: (x0 + x1) / 2, cy: (y0 + y1) / 2);
}

/// Three-point moving average that keeps both ends in place.
Stroke smooth(Stroke s) {
  if (s.length < 5) return s;
  return [
    s.first,
    for (var i = 1; i < s.length - 1; i++)
      Point(
        (s[i - 1].x + 2 * s[i].x + s[i + 1].x) / 4,
        (s[i - 1].y + 2 * s[i].y + s[i + 1].y) / 4,
      ),
    s.last,
  ];
}

/// Returns [n] points spaced evenly along [s].
Stroke resample(Stroke s, int n) {
  if (s.isEmpty) return [];
  final total = strokeLength(s);
  if (total == 0) return List.filled(n, s.first);
  final step = total / (n - 1);
  final out = <Point<double>>[s.first];
  var walked = 0.0, i = 1;
  while (out.length < n - 1) {
    final target = out.length * step;
    while (i < s.length - 1 && walked + s[i - 1].distanceTo(s[i]) < target) {
      walked += s[i - 1].distanceTo(s[i]);
      i++;
    }
    final a = s[i - 1], b = s[i], d = a.distanceTo(b);
    final f = d == 0 ? 0.0 : min(1.0, (target - walked) / d);
    out.add(Point(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f));
  }
  return out..add(s.last);
}

/// Mean distance between two strokes that have the same number of points.
double meanDistance(Stroke a, Stroke b) {
  var sum = 0.0;
  for (var i = 0; i < a.length; i++) {
    sum += a[i].distanceTo(b[i]);
  }
  return sum / a.length;
}
