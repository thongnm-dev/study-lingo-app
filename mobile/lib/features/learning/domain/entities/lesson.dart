import 'package:equatable/equatable.dart';

import 'position.dart';
import 'question.dart';
import 'unit.dart';

/// A lesson that can be played. The languages add their own cards to it.
class Lesson extends StudyUnit {
  Lesson.fromJson(super.json)
    : passRatio = (json['passRatio'] as num).toDouble(),
      questions = listOf(json['questions'], Question.fromJson),
      saved = json['position'] == null || json['savedAt'] == null
          ? null
          : Draft(
              position: Position.fromJson(json['position'] as Json),
              savedAt: DateTime.parse(json['savedAt'] as String),
            ),
      finishedAt = switch (json['finishedAt']) {
        final String at => DateTime.parse(at),
        _ => null,
      },
      super.fromJson();

  final double passRatio;
  final List<Question> questions;

  /// Where the server last saw the learner.
  final Draft? saved;
  final DateTime? finishedAt;

  @override
  List<Object?> get props => [
    ...super.props,
    passRatio,
    questions,
    saved,
    finishedAt,
  ];
}

class Example extends Equatable {
  Example.fromJson(Json json)
    : text = json['text'] as String,
      pinyin = json['pinyin'] as String? ?? '',
      meaning = json['vi'] as String,
      audio = json['audio'] as String? ?? '';

  final String text;

  /// Chinese only.
  final String pinyin;
  final String meaning;
  final String audio;

  @override
  List<Object?> get props => [text, pinyin, meaning, audio];
}

class Mistake extends Equatable {
  Mistake.fromJson(Json json)
    : wrong = json['wrong'] as String,
      right = json['right'] as String,
      why = json['whyVi'] as String;

  final String wrong;
  final String right;
  final String why;

  @override
  List<Object?> get props => [wrong, right, why];
}
