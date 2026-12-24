import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../learning/domain/entities/unit.dart';
import '../../../../learning/domain/repositories/study_repository.dart';
import '../../../../learning/presentation/bloc/sync_cubit.dart';
import '../../domain/entities/japanese_script.dart';

typedef KanaQuestion = ({
  String itemId,
  JapaneseScript script,
  String symbol,
  List<String> options,
});

List<KanaQuestion> kanaQuestions(Json json) => listOf(
  json['questions'],
  (q) => (
    itemId: q['itemId'] as String,
    script: JapaneseScript.values.byName(q['script'] as String),
    symbol: q['symbol'] as String,
    options: strings(q['options']),
  ),
);

class KanaTestState extends Equatable {
  const KanaTestState({
    this.started = false,
    this.answers = const [],
    this.result,
    this.error,
  });

  final bool started;

  /// Empty for a character the learner doesn't know.
  final List<String> answers;
  final ({bool passed, int correct, int total})? result;
  final String? error;

  @override
  List<Object?> get props => [started, answers, result, error];
}

/// The short test for learners who already know Kana. The server grades it.
class KanaTestCubit extends Cubit<KanaTestState> {
  KanaTestCubit(this._repository, this._sync, this.questions)
    : super(const KanaTestState());

  final StudyRepository _repository;
  final SyncCubit _sync;
  final List<KanaQuestion> questions;
  final _id = const Uuid().v4();

  void start() => emit(const KanaTestState(started: true));

  Future<void> answer(String romaji) async {
    emit(KanaTestState(started: true, answers: [...state.answers, romaji]));
    if (state.answers.length == questions.length) await send();
  }

  Future<void> send() async {
    final answers = state.answers;
    emit(KanaTestState(started: true, answers: answers));
    try {
      final json = await _repository.post('ja', '/kana-test', {
        'id': _id,
        'answers': [
          for (final (i, q) in questions.indexed)
            {'itemId': q.itemId, 'romaji': answers[i]},
        ],
      });
      if (json['passed'] as bool) _sync.changed();
      if (isClosed) return;
      emit(
        KanaTestState(
          started: true,
          answers: answers,
          result: (
            passed: json['passed'] as bool,
            correct: json['correct'] as int,
            total: json['total'] as int,
          ),
        ),
      );
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(KanaTestState(started: true, answers: answers, error: e.message));
    }
  }
}
