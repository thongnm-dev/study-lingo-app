import '../../../config/router/route_names.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/domain/entities/lesson.dart';
import '../../learning/domain/entities/unit.dart';

/// The kinds of lessons that run side by side in a stage.
enum JapaneseTrack {
  script,
  vocabulary,
  grammar,
  skill,
  levelTest;

  static JapaneseTrack parse(String name) =>
      name == 'level_test' ? levelTest : values.byName(name);

  String label(AppLocalizations l10n) => switch (this) {
    script => l10n.jaScriptGroup,
    vocabulary => l10n.sectionVocabulary,
    grammar => l10n.sectionGrammar,
    skill => l10n.sectionSkills,
    levelTest => l10n.studyLevelTest,
  };
}

class JapaneseUnit extends StudyUnit {
  JapaneseUnit.fromJson(super.json)
    : track = JapaneseTrack.parse(json['track'] as String),
      super.fromJson();

  final JapaneseTrack track;

  String get path => RouteNames.centerSection('ja', 'lessons/$id');

  @override
  List<Object?> get props => [...super.props, track];
}

class JapaneseStage extends StudyGroup {
  JapaneseStage.fromJson(super.json)
    : kana = json['kana'] as bool,
      lessons = listOf(json['lessons'], JapaneseUnit.fromJson),
      super.fromJson();

  /// The stage before N5, for the two alphabets.
  final bool kana;
  final List<JapaneseUnit> lessons;

  @override
  List<Object?> get props => [...super.props, kana, lessons];
}

/// Stages up to a JLPT level, Kana first.
class JapaneseRoadmap extends Roadmap {
  JapaneseRoadmap.fromJson(super.json)
    : stages = listOf(json['stages'], JapaneseStage.fromJson),
      _next = switch (json['next']) {
        final Json next => (
          JapaneseUnit.fromJson(next),
          next['stageTitleVi'] as String,
        ),
        _ => null,
      };

  final List<JapaneseStage> stages;
  final (JapaneseUnit, String stage)? _next;

  @override
  NextUp? next(AppLocalizations l10n) => switch (_next) {
    (final unit, final stage) => NextUp(
      path: unit.path,
      title: unit.title,
      detail: l10n.jaNextDetail(stage, unit.track.label(l10n), unit.minutes),
      action: l10n.studyNextLesson(unit.title),
      started: unit.state == UnitState.inProgress,
    ),
    null => null,
  };

  @override
  List<Object?> get props => [progress, stages, _next];
}

class JapaneseLesson extends Lesson {
  JapaneseLesson.fromJson(super.json)
    : kana = listOf(
        json['kana'],
        (k) => (
          id: k['id'] as String,
          script: k['script'] == 'katakana' ? 'Katakana' : 'Hiragana',
          symbol: k['symbol'] as String,
          romaji: k['romaji'] as String,
          mnemonic: k['mnemonicVi'] as String? ?? '',
          audio: k['audio'] as String? ?? '',
        ),
      ),
      kanji = listOf(
        json['kanji'],
        (k) => (
          id: k['id'] as String,
          symbol: k['symbol'] as String,
          meaning: k['vi'] as String,
          hanViet: k['hanViet'] as String,
          radical: k['radical'] as String,
          strokes: k['strokeCount'] as int,
          on: strings(k['on']),
          kun: strings(k['kun']),
        ),
      ),
      vocab = listOf(
        json['vocab'],
        (v) => (
          id: v['id'] as String,
          written: v['written'] as String,
          kana: v['kana'] as String,
          kind: v['pos'] as String,
          pitch: v['pitchAccent'] as int?,
          hanViet: v['hanViet'] as String? ?? '',
          meaning: v['vi'] as String,
          audio: v['audio'] as String? ?? '',
          examples: listOf(v['examples'], Example.fromJson),
        ),
      ),
      grammar = listOf(
        json['grammar'],
        (g) => (
          id: g['id'] as String,
          pattern: g['pattern'] as String,
          meaning: g['vi'] as String,
          connection: strings(g['connection']),
          politeness: g['politeness'] as String,
          explanation: g['explanationVi'] as String,
          examples: listOf(g['examples'], Example.fromJson),
          mistakes: listOf(g['mistakes'], Mistake.fromJson),
        ),
      ),
      super.fromJson();

  final List<
    ({
      String id,
      String script,
      String symbol,
      String romaji,
      String mnemonic,
      String audio,
    })
  >
  kana;
  final List<
    ({
      String id,
      String symbol,
      String meaning,
      String hanViet,
      String radical,
      int strokes,
      List<String> on,
      List<String> kun,
    })
  >
  kanji;
  final List<
    ({
      String id,
      String written,
      String kana,
      String kind,
      int? pitch,
      String hanViet,
      String meaning,
      String audio,
      List<Example> examples,
    })
  >
  vocab;
  final List<
    ({
      String id,
      String pattern,
      String meaning,
      List<String> connection,
      String politeness,
      String explanation,
      List<Example> examples,
      List<Mistake> mistakes,
    })
  >
  grammar;
}
