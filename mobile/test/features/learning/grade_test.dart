import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/features/learning/domain/entities/position.dart';
import 'package:study_lingo/features/learning/domain/entities/question.dart';
import 'package:study_lingo/features/learning/domain/entities/unit.dart';
import 'package:study_lingo/features/learning/domain/services/grade.dart';

import '../../helpers/fake_study.dart';

void main() {
  // The same file tests the server and the web app.
  final cases = File(
    '../backend/internal/modules/learning/domain/testdata/grading_cases.json',
  ).readAsStringSync();
  for (final c in listOf(jsonDecode(cases), (json) => json)) {
    test('grades like the server: ${c['name']}', () {
      expect(
        grade(
          QuestionType.parse(c['type'] as String),
          c['key'] as Json,
          c['answer'] as Json,
        ),
        c['correct'],
      );
    });
  }

  group('score', () {
    final questions = [
      for (final (id, practice) in [('p', true), ('a', false), ('b', false)])
        Question.fromJson(
          question(id, 'choice', {}, {'choice': 'x'}, practice: practice),
        ),
    ];
    Map<String, Given> answers(Map<String, String> choices) => {
      for (final e in choices.entries)
        e.key: Given({'choice': e.value}, DateTime.utc(2026)),
    };

    test('counts only the final test', () {
      final score = Score.of(
        questions,
        answers({'p': 'sai', 'a': 'x', 'b': 'sai'}),
        0.8,
      );
      expect((score.correct, score.total, score.passed), (1, 2, false));
      expect(score.wrong.single.id, 'b');
    });

    test('an unanswered question fails even without a pass mark', () {
      expect(Score.of(questions, answers({'a': 'x'}), 0).passed, isFalse);
      expect(
        Score.of(questions, answers({'a': 'x', 'b': 'sai'}), 0).passed,
        isTrue,
      );
    });
  });
}
