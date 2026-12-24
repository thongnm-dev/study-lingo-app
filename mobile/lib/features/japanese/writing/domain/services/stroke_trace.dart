import 'dart:math';

import 'package:equatable/equatable.dart';

import '../../../../../core/stroke/geometry.dart';

enum TraceKind { right, wrongOrder, reversed, tooFar }

/// Whether a traced stroke was the one asked for. [template] is the stroke
/// that was traced instead.
class StrokeTrace extends Equatable {
  const StrokeTrace(this.kind, {this.template});

  final TraceKind kind;
  final int? template;

  @override
  List<Object?> get props => [kind, template];
}

const _points = 24;
const _margin = 0.03;
const _far = 0.16;

/// Compares a stroke with the faint one below it. Unlike the scorer it looks
/// at the position, as the learner writes on top of the model. Must give the
/// same answers as `traceJa` on the web.
StrokeTrace traceJapanese(Stroke written, List<Stroke> template, int index) {
  final w = resample(written, _points);
  final forward = [
    for (final t in template) meanDistance(w, resample(t, _points)),
  ];
  final backward = [
    for (final t in template)
      meanDistance(w, resample(t.reversed.toList(), _points)),
  ];
  final near = [
    for (var i = 0; i < template.length; i++) min(forward[i], backward[i]),
  ];
  final closest = near.indexOf(near.reduce(min));
  if (near[closest] + _margin < near[index]) {
    return StrokeTrace(TraceKind.wrongOrder, template: closest);
  }
  if (backward[index] + _margin < forward[index]) {
    return const StrokeTrace(TraceKind.reversed);
  }
  return StrokeTrace(
    forward[index] > _far ? TraceKind.tooFar : TraceKind.right,
  );
}
