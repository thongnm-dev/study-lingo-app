import 'package:equatable/equatable.dart';

import '../../../config/router/route_names.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/domain/entities/lesson.dart';
import '../../learning/domain/entities/unit.dart';

/// One of the five steps through a text.
class ChineseStep extends StudyUnit {
  ChineseStep.fromJson(super.json) : super.fromJson();

  String pathIn(String textId) =>
      RouteNames.centerSection('zh', 'units/$textId/steps/$id');
}

/// A text with its dialogue, studied in five steps.
class ChineseText extends StudyGroup {
  ChineseText.fromJson(super.json)
    : minutes = json['minutes'] as int,
      steps = listOf(json['steps'], ChineseStep.fromJson),
      dialogue = listOf(json['dialogue'], DialogueLine.fromJson),
      super.fromJson();

  final int minutes;
  final List<ChineseStep> steps;

  /// Empty on the path, given on the page of the text.
  final List<DialogueLine> dialogue;

  @override
  List<Object?> get props => [...super.props, minutes, steps, dialogue];
}

class DialogueLine extends Equatable {
  DialogueLine.fromJson(Json json)
    : speaker = json['speaker'] as String,
      text = json['text'] as String,
      pinyin = json['pinyin'] as String,
      meaning = json['vi'] as String,
      audio = json['audio'] as String? ?? '';

  final String speaker;
  final String text;
  final String pinyin;
  final String meaning;
  final String audio;

  @override
  List<Object?> get props => [speaker, text, pinyin, meaning, audio];
}

class ChineseRoadmap extends Roadmap {
  ChineseRoadmap.fromJson(super.json)
    : texts = listOf(json['units'], ChineseText.fromJson),
      _next = switch (json['next']) {
        final Json next => (
          step: ChineseStep.fromJson(next),
          number: next['number'] as int,
          textId: next['textUnitId'] as String,
          textTitle: next['textUnitTitleVi'] as String,
        ),
        _ => null,
      };

  final List<ChineseText> texts;
  final ({ChineseStep step, int number, String textId, String textTitle})?
  _next;

  @override
  NextUp? next(AppLocalizations l10n) => switch (_next) {
    (:final step, :final number, :final textId, :final textTitle) => NextUp(
      path: step.pathIn(textId),
      title: textTitle,
      detail: l10n.zhNextDetail(number, step.title, step.minutes),
      action: number == 1
          ? l10n.zhNextText(textTitle)
          : l10n.zhNextStep(number, step.title),
      started: number > 1 || step.state == UnitState.inProgress,
    ),
    null => null,
  };

  @override
  List<Object?> get props => [progress, texts, _next];
}

class ChineseLesson extends Lesson {
  ChineseLesson.fromJson(super.json)
    : showsDialogue = const {'listen', 'retell'}.contains(json['type']),
      textTitle = json['textUnitTitleVi'] as String,
      dialogue = listOf(json['dialogue'], DialogueLine.fromJson),
      vocab = listOf(
        json['vocab'],
        (v) => (
          id: v['id'] as String,
          word: v['simplified'] as String,
          pinyin: v['pinyin'] as String,
          hanViet: v['hanViet'] as String,
          kind: v['pos'] as String,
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
          wordOrder: strings(g['wordOrder']),
          contrast: g['contrastVi'] as String? ?? '',
          explanation: g['explanationVi'] as String,
          examples: listOf(g['examples'], Example.fromJson),
          mistakes: listOf(g['mistakes'], Mistake.fromJson),
        ),
      ),
      hanzi = listOf(
        json['hanzi'],
        (h) => (
          id: h['id'] as String,
          symbol: h['simplified'] as String,
          pinyin: h['pinyin'] as String,
          hanViet: h['hanViet'] as String,
          meaning: h['vi'] as String,
          radical: h['radical'] as String,
          strokes: h['strokeCount'] as int,
          mnemonic: h['mnemonicVi'] as String? ?? '',
          writable: h['writable'] as bool,
        ),
      ),
      super.fromJson();

  /// The first and last steps work with the whole dialogue.
  final bool showsDialogue;
  final String textTitle;
  final List<DialogueLine> dialogue;
  final List<
    ({
      String id,
      String word,
      String pinyin,
      String hanViet,
      String kind,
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
      List<String> wordOrder,
      String contrast,
      String explanation,
      List<Example> examples,
      List<Mistake> mistakes,
    })
  >
  grammar;
  final List<
    ({
      String id,
      String symbol,
      String pinyin,
      String hanViet,
      String meaning,
      String radical,
      int strokes,
      String mnemonic,
      bool writable,
    })
  >
  hanzi;
}
