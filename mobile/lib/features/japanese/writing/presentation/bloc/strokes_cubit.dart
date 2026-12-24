import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/character_strokes.dart';
import '../../domain/repositories/japanese_stroke_repository.dart';

class StrokesState extends Equatable {
  const StrokesState({this.strokes, this.failed = false});

  /// Null while loading and after a failure.
  final Map<String, CharacterStrokes>? strokes;
  final bool failed;

  @override
  List<Object?> get props => [strokes, failed];
}

/// Loads model strokes. Without them characters still show in the font.
class StrokesCubit extends Cubit<StrokesState> {
  StrokesCubit(this._repository) : super(const StrokesState());

  final JapaneseStrokeRepository _repository;

  Future<void> load(Iterable<String> symbols) async {
    try {
      final strokes = await _repository.fetch(symbols);
      if (!isClosed) emit(StrokesState(strokes: strokes));
    } on AuthException {
      if (!isClosed) emit(const StrokesState(failed: true));
    }
  }
}
