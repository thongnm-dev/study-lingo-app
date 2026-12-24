import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/study_repository.dart';
import '../../domain/services/grade.dart';
import 'sync_cubit.dart';

/// Where the grammar point stands in the review schedule.
enum Scheduling { already, adding, added, failed }

class PracticeState extends Equatable {
  const PracticeState({
    this.index = 0,
    this.answers = const {},
    this.score,
    this.scheduling = Scheduling.adding,
  });

  final int index;

  /// By question id.
  final Map<String, Answer> answers;

  /// Set at the end.
  final ({int correct, int total, bool passed})? score;
  final Scheduling scheduling;

  @override
  List<Object?> get props => [index, answers, score, scheduling];
}

/// Practices one grammar point. Passing puts it in the review schedule and
/// leaves the progress on the path alone.
class PracticeCubit extends Cubit<PracticeState> {
  PracticeCubit(
    this._repository,
    this._sync, {
    required this.lang,
    required this.practice,
  }) : super(const PracticeState());

  static const _passRatio = 0.8;

  final StudyRepository _repository;
  final SyncCubit _sync;
  final String lang;
  final PointPractice practice;

  void answer(Question question, Answer given) => emit(
    PracticeState(
      index: state.index,
      answers: {...state.answers, question.id: given},
    ),
  );

  Future<void> next() async {
    final PracticeState(:index, :answers) = state;
    if (index + 1 < practice.questions.length) {
      return emit(PracticeState(index: index + 1, answers: answers));
    }
    // Every question counts: this is practice as a whole, not a test.
    final results = [
      for (final q in practice.questions)
        ?grade(q.type, q.key, answers[q.id] ?? const {}),
    ];
    final correct = results.where((right) => right).length;
    final score = (
      correct: correct,
      total: results.length,
      passed: results.isEmpty || correct / results.length >= _passRatio,
    );
    void show(Scheduling scheduling) => emit(
      PracticeState(
        index: index + 1,
        answers: answers,
        score: score,
        scheduling: scheduling,
      ),
    );
    if (practice.scheduled) return show(Scheduling.already);
    show(Scheduling.adding);
    if (!score.passed) return;
    try {
      await _repository.saveItem(lang, practice.id);
      _sync.changed();
      if (!isClosed) show(Scheduling.added);
    } on AuthException {
      if (!isClosed) show(Scheduling.failed);
    }
  }

  void restart() => emit(const PracticeState());
}
