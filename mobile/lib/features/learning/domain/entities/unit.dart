import 'package:equatable/equatable.dart';

import '../../../../l10n/app_localizations.dart';

enum UnitState {
  locked,
  open,
  inProgress,
  completed;

  static UnitState parse(String name) => switch (name) {
    'open' => open,
    'in_progress' => inProgress,
    'completed' => completed,
    _ => locked,
  };
}

typedef Json = Map<String, dynamic>;

List<T> listOf<T>(Object? json, T Function(Json json) parse) => [
  for (final item in json as List? ?? const []) parse(item as Json),
];

List<String> strings(Object? json) => (json as List? ?? const []).cast();

/// One lesson on the path. The languages add their own type to it.
class StudyUnit extends Equatable {
  StudyUnit.fromJson(Json json)
    : id = json['id'] as String,
      title = json['titleVi'] as String,
      intro = json['introVi'] as String,
      minutes = json['minutes'] as int,
      draft = json['draft'] as bool,
      state = UnitState.parse(json['state'] as String),
      requires = [
        for (final r in json['requires'] as List? ?? const [])
          (r as Json)['titleVi'] as String,
      ];

  final String id;
  final String title;
  final String intro;
  final int minutes;

  /// Not reviewed by a teacher yet.
  final bool draft;
  final UnitState state;

  /// Titles of the lessons still missing before this one opens.
  final List<String> requires;

  @override
  List<Object?> get props => [
    id,
    title,
    intro,
    minutes,
    draft,
    state,
    requires,
  ];
}

class Progress extends Equatable {
  Progress.fromJson(Json json)
    : done = json['done'] as int,
      total = json['total'] as int;

  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;

  @override
  List<Object?> get props => [done, total];
}

/// A chapter, stage or text: what holds lessons in each language.
class StudyGroup extends Equatable {
  StudyGroup.fromJson(Json json)
    : id = json['id'] as String,
      title = json['titleVi'] as String,
      intro = json['introVi'] as String,
      draft = json['draft'] as bool,
      progress = Progress.fromJson(json['progress'] as Json);

  final String id;
  final String title;
  final String intro;
  final bool draft;
  final Progress progress;

  @override
  List<Object?> get props => [id, title, intro, draft, progress];
}

/// What to study next, told in the words of its language.
class NextUp {
  const NextUp({
    required this.path,
    required this.title,
    required this.detail,
    required this.action,
    required this.started,
  });

  final String path;
  final String title;
  final String detail;

  /// Button label that leads to it from the end of a lesson.
  final String action;
  final bool started;
}

/// The path of one level. Each language has its own structure below it.
abstract class Roadmap extends Equatable {
  Roadmap(Json json) : progress = Progress.fromJson(json['progress'] as Json);

  final Progress progress;

  NextUp? next(AppLocalizations l10n);
}
