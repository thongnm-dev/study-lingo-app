import '../../../config/router/route_names.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/domain/entities/lesson.dart';
import '../../learning/domain/entities/unit.dart';

enum EnglishLessonType {
  vocabulary,
  grammar,
  listening,
  speaking,
  reading,
  writing,
  levelTest;

  static EnglishLessonType parse(String name) =>
      name == 'level_test' ? levelTest : values.byName(name);

  String label(AppLocalizations l10n) => switch (this) {
    vocabulary => l10n.sectionVocabulary,
    grammar => l10n.sectionGrammar,
    listening => l10n.skillListening,
    speaking => l10n.skillSpeaking,
    reading => l10n.skillReading,
    writing => l10n.skillWriting,
    levelTest => l10n.studyLevelTest,
  };
}

class EnglishUnit extends StudyUnit {
  EnglishUnit.fromJson(super.json)
    : type = EnglishLessonType.parse(json['type'] as String),
      super.fromJson();

  final EnglishLessonType type;

  String get path => RouteNames.centerSection('en', 'lessons/$id');

  @override
  List<Object?> get props => [...super.props, type];
}

class EnglishChapter extends StudyGroup {
  EnglishChapter.fromJson(super.json)
    : lessons = listOf(json['lessons'], EnglishUnit.fromJson),
      super.fromJson();

  final List<EnglishUnit> lessons;

  @override
  List<Object?> get props => [...super.props, lessons];
}

/// Chapters of lessons, each about one situation.
class EnglishRoadmap extends Roadmap {
  EnglishRoadmap.fromJson(super.json)
    : chapters = listOf(json['chapters'], EnglishChapter.fromJson),
      _next = switch (json['next']) {
        final Json next => (
          EnglishUnit.fromJson(next),
          next['chapterTitleVi'] as String,
        ),
        _ => null,
      };

  final List<EnglishChapter> chapters;
  final (EnglishUnit, String chapter)? _next;

  @override
  NextUp? next(AppLocalizations l10n) => switch (_next) {
    (final unit, final chapter) => NextUp(
      path: unit.path,
      title: unit.title,
      detail: l10n.enNextDetail(chapter, unit.type.label(l10n), unit.minutes),
      action: l10n.studyNextLesson(unit.title),
      started: unit.state == UnitState.inProgress,
    ),
    null => null,
  };

  @override
  List<Object?> get props => [progress, chapters, _next];
}

class EnglishLesson extends Lesson {
  EnglishLesson.fromJson(super.json)
    : vocab = listOf(
        json['vocab'],
        (v) => (
          id: v['id'] as String,
          word: v['headword'] as String,
          kind: v['pos'] as String,
          ipaUs: v['ipaUs'] as String,
          ipaUk: v['ipaUk'] as String? ?? '',
          meaning: v['vi'] as String,
          audio: v['audio'] as String? ?? '',
          examples: listOf(v['examples'], Example.fromJson),
        ),
      ),
      grammar = listOf(
        json['grammar'],
        (g) => (
          id: g['id'] as String,
          title: g['titleVi'] as String,
          formula: strings(g['formula']),
          usage: g['usageVi'] as String,
          explanation: g['explanationVi'] as String,
          examples: listOf(g['examples'], Example.fromJson),
          mistakes: listOf(g['mistakes'], Mistake.fromJson),
        ),
      ),
      super.fromJson();

  final List<
    ({
      String id,
      String word,
      String kind,
      String ipaUs,
      String ipaUk,
      String meaning,
      String audio,
      List<Example> examples,
    })
  >
  vocab;
  final List<
    ({
      String id,
      String title,
      List<String> formula,
      String usage,
      String explanation,
      List<Example> examples,
      List<Mistake> mistakes,
    })
  >
  grammar;
}
