import 'package:equatable/equatable.dart';

import 'question.dart';
import 'unit.dart';

/// How well something is remembered, and when to review it again.
class ReviewState extends Equatable {
  ReviewState.fromJson(Json json)
    : dueAt = DateTime.parse(json['dueAt'] as String),
      strength = json['strength'] as int;

  final DateTime dueAt;

  /// From 0, not reviewed yet, to 4.
  final int strength;

  @override
  List<Object?> get props => [dueAt, strength];
}

/// The lesson that teaches a word or a grammar point, told in the words of its
/// language.
class LessonLink {
  const LessonLink({
    required this.unit,
    required this.title,
    required this.path,
    required this.group,
  });

  final StudyUnit unit;
  final String title;
  final String path;

  /// What the list is grouped by. Neighbors with the same id share a heading.
  final ({String id, String title}) group;
}

/// A word or a grammar point with its place in the review schedule.
class LibraryEntry<T> {
  LibraryEntry.fromJson(
    Json json,
    T Function(Json json) parse,
    LessonLink Function(Json json) link,
  ) : id = json['id'] as String,
      item = parse(json),
      review = switch (json['card']) {
        final Json card => ReviewState.fromJson(card),
        _ => null,
      },
      lesson = link(json['lesson'] as Json),
      search = json['search'] as String;

  final String id;
  final T item;

  /// Null while it is not in the schedule.
  final ReviewState? review;
  final LessonLink lesson;

  /// Everything it can be found by, in the form of `searchable`.
  final String search;
}

/// The exercises of one grammar point.
class PointPractice {
  PointPractice.fromJson(Json json)
    : id = json['id'] as String,
      scheduled = json['card'] != null,
      questions = listOf(json['questions'], Question.fromJson);

  final String id;
  final bool scheduled;
  final List<Question> questions;
}

/// What waits for review today.
class ReviewSummary extends Equatable {
  ReviewSummary.fromJson(Json json)
    : words = json['vocab'] as int,
      points = json['grammar'] as int,
      nextAt = _date(json['nextAt']);

  final int words;
  final int points;
  final DateTime? nextAt;

  int get due => words + points;

  @override
  List<Object?> get props => [words, points, nextAt];
}

/// One card to review, a [word] or a [point].
class DueCard<W, P> {
  DueCard._(Json json, W Function(Json) word, P Function(Json) point)
    : id = json['cardId'] as String,
      days = (json['days'] as List).cast(),
      word = switch (json['vocab']) {
        final Json vocab => word(vocab),
        _ => null,
      },
      point = switch (json['grammar']) {
        final Json grammar => point(grammar),
        _ => null,
      };

  final String id;

  /// Days until it comes back, by rating.
  final List<int> days;
  final W? word;
  final P? point;
}

/// The cards of one sitting. [total] counts all that are due.
class DueCards<W, P> {
  DueCards.fromJson(
    Json json, {
    required W Function(Json) word,
    required P Function(Json) point,
  }) : total = json['total'] as int,
       nextAt = _date(json['nextAt']),
       cards = listOf(
         json['cards'],
         (card) => DueCard<W, P>._(card, word, point),
       );

  final int total;
  final DateTime? nextAt;
  final List<DueCard<W, P>> cards;
}

DateTime? _date(Object? json) =>
    json == null ? null : DateTime.parse(json as String);
