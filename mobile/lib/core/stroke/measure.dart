import 'dart:math';

import 'assign.dart';
import 'geometry.dart';

/// How one written stroke differs from the template stroke it matches best.
class StrokeMeasure {
  const StrokeMeasure({
    required this.written,
    required this.template,
    required this.shape,
    required this.offset,
    required this.lengthRatio,
    required this.reversedGain,
  });

  /// Index in the learner's writing order, from 0.
  final int written;

  /// Index of the matching template stroke, from 0.
  final int template;

  /// Shape difference ignoring position; 0 is identical.
  final double shape;

  /// Distance between the stroke centres inside the character.
  final double offset;

  /// Length relative to the template stroke.
  final double lengthRatio;

  /// Positive when the stroke fits better drawn in the opposite direction.
  final double reversedGain;
}

/// Geometry-only comparison of a written character with a template. Whether
/// the writing passes is decided by each language's own scorer.
class Measurement {
  const Measurement({
    required this.strokes,
    required this.missing,
    required this.extra,
    required this.reorderGain,
    required this.fit,
  });

  final List<StrokeMeasure> strokes;

  /// Template strokes nothing was written for.
  final List<int> missing;

  /// Written strokes that match no template stroke.
  final List<int> extra;

  /// Average improvement from reordering, over the strokes that move.
  final double reorderGain;

  /// Mean difference of the whole character including stroke positions; used to
  /// compare with lookalikes. Infinite when the stroke counts differ.
  final double fit;
}

const _samples = 24;

/// Anything shorter is an accidental touch, not even a dot stroke.
const _minStroke = 0.015;

/// Moves the writing to the template's centre and size, allowing up to 25%
/// difference between the horizontal and vertical scale.
List<Stroke> _align(List<Stroke> written, List<Stroke> template) {
  final a = boundsOf(written.expand((s) => s));
  final b = boundsOf(template.expand((s) => s));
  final uniform = max(b.w, b.h) / max(max(a.w, a.h), 1e-6);
  double axis(double from, double to) {
    if (to < 0.2 || from < 1e-6) return uniform;
    return min(uniform * 1.25, max(uniform / 1.25, to / from));
  }

  final sx = axis(a.w, b.w), sy = axis(a.h, b.h);
  return [
    for (final s in written)
      [
        for (final p in s)
          Point((p.x - a.cx) * sx + b.cx, (p.y - a.cy) * sy + b.cy),
      ],
  ];
}

Measurement measure(List<Stroke> rawWritten, List<Stroke> template) {
  final cleaned = [
    for (final s in rawWritten)
      if (s.length > 1 && strokeLength(s) >= _minStroke) smooth(s),
  ];
  if (cleaned.isEmpty) {
    return Measurement(
      strokes: const [],
      missing: [for (var i = 0; i < template.length; i++) i],
      extra: const [],
      reorderGain: 0,
      fit: double.infinity,
    );
  }
  final written = [
    for (final s in _align(cleaned, template)) resample(s, _samples),
  ];
  final model = [for (final s in template) resample(s, _samples)];
  final forward = [
    for (final w in written) [for (final m in model) meanDistance(w, m)],
  ];
  final cost = [
    for (var i = 0; i < written.length; i++)
      [
        for (var j = 0; j < model.length; j++)
          min(
            forward[i][j],
            meanDistance(written[i].reversed.toList(), model[j]),
          ),
      ],
  ];

  final wide = written.length <= model.length;
  final matched = assign(
    wide
        ? cost
        : [
            for (var j = 0; j < model.length; j++)
              [for (final row in cost) row[j]],
          ],
  );
  final pairs = [
    for (var i = 0; i < matched.length; i++)
      wide ? (w: i, t: matched[i]) : (w: matched[i], t: i),
  ]..sort((a, b) => a.w.compareTo(b.w));

  final sameCount = written.length == model.length;
  var reorderGain = 0.0;
  final moved = pairs.where((p) => p.w != p.t);
  if (sameCount && moved.isNotEmpty) {
    for (final p in moved) {
      reorderGain += cost[p.w][p.w] - cost[p.w][p.t];
    }
    reorderGain /= moved.length;
  }

  var fit = double.infinity;
  if (sameCount) {
    fit = 0;
    for (var i = 0; i < model.length; i++) {
      fit += forward[i][i];
    }
    fit /= model.length;
  }

  final usedW = {for (final p in pairs) p.w};
  final usedT = {for (final p in pairs) p.t};
  return Measurement(
    strokes: [
      for (final p in pairs) _compare(written[p.w], model[p.t], p.w, p.t),
    ],
    missing: [
      for (var j = 0; j < model.length; j++)
        if (!usedT.contains(j)) j,
    ],
    extra: [
      for (var i = 0; i < written.length; i++)
        if (!usedW.contains(i)) i,
    ],
    reorderGain: reorderGain,
    fit: fit,
  );
}

StrokeMeasure _compare(Stroke w, Stroke m, int written, int template) {
  final cw = centroid(w), cm = centroid(m);
  final centred = [for (final p in w) p - cw + cm];
  final forward = meanDistance(centred, m);
  final backward = meanDistance(centred.reversed.toList(), m);
  return StrokeMeasure(
    written: written,
    template: template,
    shape: min(forward, backward),
    offset: cw.distanceTo(cm),
    lengthRatio: strokeLength(w) / max(strokeLength(m), 1e-6),
    reversedGain: forward - backward,
  );
}
