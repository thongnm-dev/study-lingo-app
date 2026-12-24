import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/route_names.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/domain/entities/unit.dart';
import '../../learning/presentation/pages/lesson_player.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import '../../learning/presentation/widgets/study_text.dart';
import '../../learning/presentation/widgets/study_view.dart';
import '../../learning/presentation/widgets/unit_widgets.dart';
import 'chinese_study.dart';
import 'dialogue_view.dart';

/// The path by texts, each with its five steps in a row.
class ChineseRoadmapView extends StatelessWidget {
  const ChineseRoadmapView({super.key});

  @override
  Widget build(BuildContext context) => StudyView<ChineseRoadmap>(
    lang: 'zh',
    path: '/roadmap',
    parse: ChineseRoadmap.fromJson,
    builder: (context, roadmap) {
      final l10n = AppLocalizations.of(context);
      if (roadmap.texts.isEmpty) return const StudyEmpty(lang: 'zh');
      return Column(
        children: [
          for (final (i, text) in roadmap.texts.indexed)
            GroupCard(
              children: [
                GroupHead(
                  group: text,
                  eyebrow: l10n.zhText(i + 1, text.minutes),
                  onOpen: () => context.go(
                    RouteNames.centerSection('zh', 'roadmap/${text.id}'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, step) in text.steps.indexed)
                        Expanded(
                          child: _StepDot(
                            number: i + 1,
                            step: step,
                            path: step.pathIn(text.id),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      );
    },
  );
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.number,
    required this.step,
    required this.path,
  });

  final int number;
  final ChineseStep step;
  final String path;

  @override
  Widget build(BuildContext context) {
    final locked = step.state == UnitState.locked;
    return MergeSemantics(
      child: Semantics(
        button: !locked,
        label: AppLocalizations.of(context).unitState(step.state),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: locked ? null : () => context.push(path),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                UnitStateBadge(step.state, label: '$number'),
                const SizedBox(height: 4),
                Text(
                  step.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One text: its steps, and the dialogue to read again.
class ChineseTextView extends StatelessWidget {
  const ChineseTextView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => StudyScript(
    spans: chineseSpans,
    child: StudyView<ChineseText>(
      lang: 'zh',
      path: '/units/$id',
      parse: ChineseText.fromJson,
      builder: (context, text) {
        final l10n = AppLocalizations.of(context);
        return Column(
          children: [
            GroupCard(
              children: [
                GroupHead(
                  group: text,
                  eyebrow: l10n.studyMinutes(text.minutes),
                ),
                for (final (i, step) in text.steps.indexed)
                  UnitTile(
                    unit: step,
                    kind: l10n.zhStep(i + 1),
                    path: step.pathIn(id),
                  ),
              ],
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.zhDialogue,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    DialogueView(text.dialogue),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class ChineseLessonPage extends StatelessWidget {
  const ChineseLessonPage({
    super.key,
    required this.textId,
    required this.stepId,
  });

  final String textId;
  final String stepId;

  @override
  Widget build(BuildContext context) => LessonPlayerPage<ChineseLesson>(
    lang: 'zh',
    unitId: stepId,
    parse: ChineseLesson.fromJson,
    parseRoadmap: ChineseRoadmap.fromJson,
    cards: _cards,
    spans: chineseSpans,
    backPath: RouteNames.centerSection('zh', 'roadmap/$textId'),
  );

  static List<LessonCard> _cards(AppLocalizations l10n, ChineseLesson lesson) =>
      [
        if (lesson.showsDialogue)
          LessonCard(
            id: 'dialogue',
            builder: (_) => CardBody(
              kind: l10n.zhDialogue,
              title: lesson.textTitle,
              children: [DialogueView(lesson.dialogue)],
            ),
          ),
        for (final v in lesson.vocab)
          LessonCard(
            id: v.id,
            builder: (_) => CardBody(
              kind: l10n.studyNewWord,
              title: v.word,
              audio: v.audio,
              children: [
                Facts([
                  (l10n.zhPinyin, v.pinyin),
                  (l10n.studyHanViet, v.hanViet),
                  (l10n.studyWordClass, v.kind),
                ]),
                Meaning(v.meaning),
                Examples(v.examples),
              ],
            ),
          ),
        for (final g in lesson.grammar)
          LessonCard(
            id: g.id,
            builder: (_) => CardBody(
              kind: l10n.studyPattern,
              title: g.pattern,
              children: [
                Formula(g.wordOrder),
                if (g.contrast.isNotEmpty) Explanation(g.contrast),
                Explanation(g.explanation),
                Examples(g.examples),
                Mistakes(g.mistakes),
              ],
            ),
          ),
        for (final h in lesson.hanzi)
          LessonCard(
            id: h.id,
            builder: (_) => CardBody(
              kind: h.writable ? l10n.zhHanziWrite : l10n.zhHanziRead,
              title: h.symbol,
              glyph: true,
              children: [
                Meaning(h.meaning),
                Facts([
                  (l10n.zhPinyin, h.pinyin),
                  (l10n.studyHanViet, h.hanViet),
                  (l10n.studyRadical, h.radical),
                  (l10n.studyStrokes, '${h.strokes}'),
                ]),
                if (h.mnemonic.isNotEmpty) Explanation(h.mnemonic),
              ],
            ),
          ),
      ];
}
