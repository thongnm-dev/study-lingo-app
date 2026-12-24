import 'dart:math';
import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/stroke/geometry.dart';
import '../../../../../core/stroke/writing_result.dart';
import '../../domain/entities/character_strokes.dart';
import '../../domain/services/japanese_stroke_scorer.dart';
import '../../domain/services/stroke_trace.dart';

/// The steps towards writing a character without help.
enum WritingStep { watch, trace, write }

class CharacterState extends Equatable {
  const CharacterState({
    required this.step,
    this.ghost = false,
    this.strokes = const [],
    this.drawing = false,
    this.hint = false,
    this.slip,
    this.result,
    this.tries = 0,
    this.helped = false,
    this.issues = const {},
  });

  final WritingStep step;

  /// Whether the faint model shows while writing.
  final bool ghost;

  /// Points from 0 to 1. The last stroke still grows while [drawing].
  final List<List<Offset>> strokes;
  final bool drawing;

  /// Whether the next stroke shows.
  final bool hint;

  /// What was wrong with the stroke just traced.
  final StrokeTrace? slip;
  final WritingResult? result;

  /// How often the character was checked.
  final int tries;

  /// Whether a hint or the faint model was used.
  final bool helped;

  /// Problems at the first try.
  final Set<WritingIssueKind> issues;

  int get done => strokes.length - (drawing ? 1 : 0);

  CharacterState copyWith({
    WritingStep? step,
    bool? ghost,
    List<List<Offset>>? strokes,
    bool? drawing,
    bool? hint,
    StrokeTrace? Function()? slip,
    WritingResult? Function()? result,
    int? tries,
    bool? helped,
    Set<WritingIssueKind>? issues,
  }) => CharacterState(
    step: step ?? this.step,
    ghost: ghost ?? this.ghost,
    strokes: strokes ?? this.strokes,
    drawing: drawing ?? this.drawing,
    hint: hint ?? this.hint,
    slip: slip == null ? this.slip : slip(),
    result: result == null ? this.result : result(),
    tries: tries ?? this.tries,
    helped: helped ?? this.helped,
    issues: issues ?? this.issues,
  );

  @override
  List<Object?> get props => [
    step,
    ghost,
    strokes,
    drawing,
    hint,
    slip,
    result,
    tries,
    helped,
    issues,
  ];
}

/// Writing one character. Without [_template] there is nothing to check with.
class CharacterCubit extends Cubit<CharacterState> {
  CharacterCubit(
    this._template, {
    WritingStep step = WritingStep.write,
    bool ghost = false,
    this.autoCheck = false,
  }) : super(CharacterState(step: step, ghost: ghost));

  /// Shorter than this is an accidental touch.
  static const _minStroke = 0.015;

  final CharacterStrokes? _template;

  /// Whether to check as soon as there are enough strokes.
  final bool autoCheck;

  int get total => _template?.model.length ?? 0;

  /// All strokes were traced.
  bool get traced => state.step == WritingStep.trace && state.done == total;

  void start(Offset point) {
    if (traced || state.result != null) return;
    emit(
      state.copyWith(
        strokes: [
          ...state.strokes,
          [point],
        ],
        drawing: true,
        slip: () => null,
      ),
    );
  }

  void extend(Offset point) {
    if (!state.drawing) return;
    final strokes = state.strokes;
    emit(
      state.copyWith(
        strokes: [
          ...strokes.take(strokes.length - 1),
          [...strokes.last, point],
        ],
      ),
    );
  }

  void end() {
    if (!state.drawing) return;
    final written = _stroke(state.strokes.last);
    final before = state.strokes.sublist(0, state.strokes.length - 1);
    if (written.map(written.first.distanceTo).reduce(max) < _minStroke) {
      return emit(state.copyWith(strokes: before, drawing: false));
    }
    if (state.step == WritingStep.trace) {
      final trace = traceJapanese(written, _template!.model, before.length);
      if (trace.kind != TraceKind.right) {
        return emit(
          state.copyWith(strokes: before, drawing: false, slip: () => trace),
        );
      }
    }
    emit(state.copyWith(drawing: false, hint: false));
    if (autoCheck &&
        state.step == WritingStep.write &&
        state.strokes.length == total) {
      check();
    }
  }

  void undo() => emit(
    state.copyWith(strokes: state.strokes.sublist(0, state.strokes.length - 1)),
  );

  /// Empties the canvas to write again.
  void clear() => emit(
    state.copyWith(
      strokes: const [],
      drawing: false,
      hint: false,
      slip: () => null,
      result: () => null,
    ),
  );

  void go(WritingStep step) {
    clear();
    emit(state.copyWith(step: step));
  }

  void showHint() => emit(state.copyWith(hint: true, helped: true));

  void showGhost(bool on) => emit(state.copyWith(ghost: on));

  void check() {
    final result = scoreJapanese(
      [for (final s in state.strokes) _stroke(s)],
      _template!.model,
      _template.rivals,
    );
    emit(
      state.copyWith(
        result: () => result,
        tries: state.tries + 1,
        helped: state.helped || state.ghost,
        issues: state.tries == 0
            ? {for (final i in result.issues) i.kind}
            : state.issues,
      ),
    );
  }

  static Stroke _stroke(List<Offset> points) => [
    for (final p in points) Point(p.dx.clamp(0.0, 1.0), p.dy.clamp(0.0, 1.0)),
  ];
}
