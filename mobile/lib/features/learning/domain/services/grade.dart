import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

import '../entities/position.dart';
import '../entities/question.dart';

final _spaces = RegExp(r'\s+');
final _endMarks = RegExp(r'[.!?。！？…]+$');

/// Drops what says nothing about knowledge: case, spaces, the final mark and
/// the kind of apostrophe.
String _normalize(String text) => unorm
    .nfc(text.replaceAll('’', "'"))
    .toLowerCase()
    .trim()
    .replaceAll(_spaces, ' ')
    .replaceAll(_endMarks, '')
    .trim();

const _equals = DeepCollectionEquality();

/// Grades on the device for instant feedback. The server grades again by the
/// same rules; both are tested with `grading_cases.json` of the backend. Null
/// for questions the learner judges.
bool? grade(QuestionType type, Answer key, Answer given) {
  switch (type) {
    case QuestionType.choice || QuestionType.tone:
      return given['choice'] == key['choice'];
    case QuestionType.fill:
      final text = _normalize(given['text'] as String? ?? '');
      return text.isNotEmpty &&
          (key['accept'] as List? ?? const []).any(
            (a) => _normalize(a as String) == text,
          );
    case QuestionType.match:
      return _equals.equals(given['pairs'], key['pairs']);
    case QuestionType.order:
      return _equals.equals(given['order'], key['order']);
    case QuestionType.speak || QuestionType.writeHanzi:
      return null;
  }
}

class Score extends Equatable {
  const Score({
    required this.correct,
    required this.total,
    required this.passed,
    required this.wrong,
  });

  /// Only the final test counts when there is one, because the exercises have
  /// hints.
  factory Score.of(
    List<Question> questions,
    Map<String, Given> answers,
    double passRatio,
  ) {
    final hasQuiz = questions.any((q) => !q.practice);
    final counted = [
      for (final q in questions)
        if (!q.type.selfAssessed && !(hasQuiz && q.practice)) q,
    ];
    bool right(Question q) => switch (answers[q.id]) {
      final given? => grade(q.type, q.key, given.answer) == true,
      null => false,
    };
    final wrong = [
      for (final q in counted)
        if (!right(q)) q,
    ];
    final correct = counted.length - wrong.length;
    return Score(
      correct: correct,
      total: counted.length,
      passed:
          counted.every((q) => answers.containsKey(q.id)) &&
          (counted.isEmpty || correct / counted.length >= passRatio),
      wrong: wrong,
    );
  }

  final int correct;
  final int total;
  final bool passed;
  final List<Question> wrong;

  @override
  List<Object?> get props => [correct, total, passed, wrong];
}
