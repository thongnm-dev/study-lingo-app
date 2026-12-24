import 'package:equatable/equatable.dart';

import 'question.dart';
import 'unit.dart';

/// An answer that was checked, and when.
class Given extends Equatable {
  const Given(this.answer, this.at);

  Given.fromJson(Json json)
    : answer = json['answer'] as Json,
      at = DateTime.parse(json['at'] as String);

  final Answer answer;
  final DateTime at;

  Json toJson() => {'answer': answer, 'at': at.toIso8601String()};

  @override
  List<Object?> get props => [answer, at];
}

/// Where the learner is in a lesson. The web app reads and writes the same
/// format, so a lesson can move between devices.
class Position extends Equatable {
  const Position({
    required this.step,
    required this.startedAt,
    this.activeSeconds = 0,
    this.answers = const {},
  });

  Position.fromJson(Json json)
    : step = json['step'] as String,
      startedAt = DateTime.parse(json['startedAt'] as String),
      activeSeconds = (json['activeSeconds'] as num).round(),
      answers = {
        for (final e in (json['answers'] as Json).entries)
          e.key: Given.fromJson(e.value as Json),
      };

  static const intro = 'intro';
  static const quiz = 'quiz';

  /// [intro], [quiz], or the id of a card or question. Not a number, so it
  /// stays right when the lesson gets another question.
  final String step;
  final DateTime startedAt;
  final int activeSeconds;

  /// By question id.
  final Map<String, Given> answers;

  Position copyWith({
    String? step,
    int? activeSeconds,
    Map<String, Given>? answers,
  }) => Position(
    step: step ?? this.step,
    startedAt: startedAt,
    activeSeconds: activeSeconds ?? this.activeSeconds,
    answers: answers ?? this.answers,
  );

  Json toJson() => {
    'step': step,
    'startedAt': startedAt.toIso8601String(),
    'activeSeconds': activeSeconds,
    'answers': {for (final e in answers.entries) e.key: e.value.toJson()},
  };

  @override
  List<Object?> get props => [step, startedAt, activeSeconds, answers];
}

class Draft extends Equatable {
  const Draft({required this.position, required this.savedAt});

  Draft.fromJson(Json json)
    : position = Position.fromJson(json['position'] as Json),
      savedAt = DateTime.parse(json['savedAt'] as String);

  final Position position;
  final DateTime savedAt;

  Json toJson() => {
    'position': position.toJson(),
    'savedAt': savedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [position, savedAt];
}

/// What waits to be sent: a finished run through a lesson, one reviewed card or
/// one handwritten character. Its id is made here, so that sending twice is safe.
class Outgoing extends Equatable {
  const Outgoing(this.lang, Json this.attempt)
    : review = null,
      handwriting = null;

  const Outgoing.review(this.lang, Json this.review)
    : attempt = null,
      handwriting = null;

  const Outgoing.handwriting(this.lang, Json this.handwriting)
    : attempt = null,
      review = null;

  Outgoing.fromJson(Json json)
    : lang = json['lang'] as String,
      attempt = json['attempt'] as Json?,
      review = json['review'] as Json?,
      handwriting = json['handwriting'] as Json?;

  final String lang;
  final Json? attempt;
  final Json? review;
  final Json? handwriting;

  String get id => (attempt ?? review ?? handwriting)!['id'] as String;

  Json toJson() => {
    'lang': lang,
    'attempt': ?attempt,
    'review': ?review,
    'handwriting': ?handwriting,
  };

  @override
  List<Object?> get props => [lang, attempt, review, handwriting];
}
