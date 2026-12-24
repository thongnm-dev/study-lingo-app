import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../config/di/service_locator.dart';
import '../../../config/router/route_names.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/presentation/bloc/aid_cubit.dart';
import '../../learning/presentation/pages/lesson_player.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import '../../learning/presentation/widgets/study_view.dart';
import '../../learning/presentation/widgets/unit_widgets.dart';
import 'furigana.dart';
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AidCubit(getIt(), 'furigana')..load(),
    child: BlocBuilder<AidCubit, bool>(
      builder: (context, readings) => LessonPlayerPage<JapaneseLesson>(
        lang: 'ja',
        unitId: id,
        parse: JapaneseLesson.fromJson,
        parseRoadmap: JapaneseRoadmap.fromJson,
        cards: _cards,
        spans: furiganaSpans(readings: readings),
        backPath: RouteNames.centerSection('ja', 'roadmap'),
        tools: FilterChip(
          label: Text(AppLocalizations.of(context).jaFurigana),
          selected: readings,
          onSelected: (_) => context.read<AidCubit>().toggle(),
        ),
      ),
    ),
  );

  static List<LessonCard> _cards(
    AppLocalizations l10n,
    JapaneseLesson lesson,
  ) => [
    for (final k in lesson.kana)
      LessonCard(
        id: k.id,
        builder: (_) => CardBody(
          kind: k.script,
          title: k.symbol,
          audio: k.audio,
          glyph: true,
          children: [
            Facts([(l10n.jaReading, k.romaji)]),
            if (k.mnemonic.isNotEmpty) Explanation(k.mnemonic),
          ],
        ),
      ),
    for (final k in lesson.kanji)
      LessonCard(
        id: k.id,
        builder: (_) => CardBody(
          kind: 'Kanji',
          title: k.symbol,
          glyph: true,
          children: [
            Meaning(k.meaning),
            Facts([
              (l10n.studyHanViet, k.hanViet),
              (l10n.jaOn, k.on.join('、')),
              (l10n.jaKun, k.kun.join('、')),
              (l10n.studyRadical, k.radical),
              (l10n.studyStrokes, '${k.strokes}'),
            ]),
          ],
        ),
      ),
    for (final v in lesson.vocab)
      LessonCard(
        id: v.id,
        builder: (_) => CardBody(
          kind: l10n.studyNewWord,
          title: v.written,
          audio: v.audio,
          children: [
            Facts([
              (l10n.jaReading, v.kana == v.written ? '' : v.kana),
              (l10n.studyHanViet, v.hanViet),
              (l10n.studyWordClass, v.kind),
              (l10n.jaPitch, '${v.pitch ?? ''}'),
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
            Meaning(g.meaning),
            Formula(g.connection),
            Facts([
              (
                l10n.jaPoliteness,
                switch (g.politeness) {
                  'plain' => l10n.jaPlain,
                  'polite' => l10n.jaPolite,
                  'honorific' => l10n.jaHonorific,
                  _ => l10n.jaHumble,
                },
              ),
            ]),
            Explanation(g.explanation),
            Examples(g.examples),
            Mistakes(g.mistakes),
          ],
        ),
      ),
  ];
}
