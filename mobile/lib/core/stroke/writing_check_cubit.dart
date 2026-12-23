import 'dart:math';
import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'geometry.dart';
import 'stroke_templates.dart';
import 'writing_result.dart';

class WritingCheckState extends Equatable {
  const WritingCheckState({this.templates = const {}, this.result});

  final StrokeTemplates templates;

  /// Verdict on the current drawing, or null before it is checked.
  final WritingResult? result;

  @override
  List<Object?> get props => [templates, result];
}

/// Checks a drawn character on the device. Each language subclasses this with
/// its own stroke data and rules.
abstract class WritingCheckCubit extends Cubit<WritingCheckState> {
  WritingCheckCubit() : super(const WritingCheckState());

  Future<StrokeTemplates> fetchTemplates();

  WritingResult score(
    String char,
    List<Stroke> written,
    StrokeTemplates templates,
  );

  Future<void> load() async {
    final templates = await fetchTemplates();
    if (!isClosed) emit(WritingCheckState(templates: templates));
  }

  /// Scores [drawn], whose points run from 0 to 1 inside the canvas.
  void check(String char, List<List<Offset>> drawn) {
    final written = [
      for (final s in drawn) [for (final p in s) Point(p.dx, p.dy)],
    ];
    emit(
      WritingCheckState(
        templates: state.templates,
        result: score(char, written, state.templates),
      ),
    );
  }

  /// Drops the verdict once the drawing changes.
  void reset() => emit(WritingCheckState(templates: state.templates));
}
