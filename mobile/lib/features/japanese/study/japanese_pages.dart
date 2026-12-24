import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/route_names.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/presentation/pages/lesson_player.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import '../../learning/presentation/widgets/study_view.dart';
import '../../learning/presentation/widgets/unit_widgets.dart';
import '../writing/domain/entities/character.dart';
import '../writing/domain/entities/japanese_script.dart';
import '../writing/presentation/widgets/character_widgets.dart';
import 'furigana.dart';
import 'japanese_cards.dart';
import 'japanese_study.dart';

/// The path by stages, Kana first. With [stageId], only that one.
class JapaneseRoadmapView extends StatelessWidget {
  const JapaneseRoadmapView({super.key, this.stageId});

  final String? stageId;

  @override
  Widget build(BuildContext context) => StudyView<JapaneseRoadmap>(
    lang: 'ja',
    path: '/roadmap',
    parse: JapaneseRoadmap.fromJson,
    builder: (context, roadmap) {
      final l10n = AppLocalizations.of(context);
      final stages = roadmap.stages;
      // The Kana stage is number 0.
      final first = stages.firstOrNull?.kana == true ? 0 : 1;
      final shown = [
        for (final (i, stage) in stages.indexed)
          if (stageId == null || stage.id == stageId) (i + first, stage),
      ];
      if (shown.isEmpty) return StudyEmpty(lang: 'ja', gone: stageId != null);
      return Column(
        children: [
          for (final (number, stage) in shown)
            GroupCard(
              children: [
                GroupHead(
                  group: stage,
                  eyebrow: l10n.jaStage(number),
                  onOpen: stageId != null
                      ? null
                      : () => context.go(
                          RouteNames.centerSection('ja', 'roadmap/${stage.id}'),
                        ),
                ),
                if (stage.lessons.isEmpty) StudySoon(l10n.studySoon),
                for (final track in JapaneseTrack.values)
                  ..._track(context, stage, track),
              ],
            ),
        ],
      );
    },
  );

  static List<Widget> _track(
    BuildContext context,
    JapaneseStage stage,
    JapaneseTrack track,
  ) {
    final lessons = stage.lessons.where((l) => l.track == track);
    if (lessons.isEmpty) return const [];
    final name = track.label(AppLocalizations.of(context));
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Text(name, style: Theme.of(context).textTheme.titleMedium),
      ),
      for (final lesson in lessons)
        UnitTile(unit: lesson, kind: name, path: lesson.path),
    ];
  }
}

class JapaneseLessonPage extends StatelessWidget {
  const JapaneseLessonPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Furigana(
    builder: (spans, toggle) => LessonPlayerPage<JapaneseLesson>(
      lang: 'ja',
      unitId: id,
      parse: JapaneseLesson.fromJson,
      parseRoadmap: JapaneseRoadmap.fromJson,
      cards: _cards,
      spans: spans,
      backPath: RouteNames.centerSection('ja', 'roadmap'),
      tools: toggle,
      more: _writing,
    ),
  );

  /// Writing what a lesson of characters taught. Combined sounds are not
  /// written on their own.
  static Widget? _writing(JapaneseLesson lesson) {
    final script = lesson.kanji.isNotEmpty
        ? JapaneseScript.kanji
        : switch (lesson.kana.firstOrNull) {
            final k? => JapaneseScript.values.byName(k.script.toLowerCase()),
            null => null,
          };
    final symbols = [
      for (final k in lesson.kanji) k.symbol,
      if (lesson.kanji.isEmpty)
        for (final k in lesson.kana)
          if (isWritable(k.symbol)) k.symbol,
    ];
    if (script == null || symbols.isEmpty) return null;
    return Builder(
      builder: (context) => PracticeButton(
        script: script,
        symbols: symbols,
        label: AppLocalizations.of(context).jaWriteLearned(symbols.length),
        outlined: true,
      ),
    );
  }

  static List<LessonCard> _cards(
    AppLocalizations l10n,
    JapaneseLesson lesson,
  ) => [
    for (final k in lesson.kana)
      LessonCard(id: k.id, builder: (_) => JapaneseKanaCard(k)),
    for (final k in lesson.kanji)
      LessonCard(id: k.id, builder: (_) => JapaneseKanjiCard(k)),
    for (final v in lesson.vocab)
      LessonCard(id: v.id, builder: (_) => JapaneseWordCard(v)),
    for (final g in lesson.grammar)
      LessonCard(id: g.id, builder: (_) => JapanesePointCard(g)),
  ];
}
