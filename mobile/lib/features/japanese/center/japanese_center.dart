import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/app_router.dart';
import '../../../config/router/route_names.dart';
import '../../../core/constants/app_icons.dart';
import '../../../l10n/app_localizations.dart';
import '../../center/presentation/center_menu.dart';
import '../../center/presentation/widgets/center_tiles.dart';
import '../study/japanese_library.dart';
import '../study/japanese_pages.dart';
import '../study/japanese_study.dart';
import '../writing/domain/entities/japanese_script.dart';

/// Japanese center: the three scripts are the way in.
final japaneseCenter = CenterMenu(
  lang: 'ja',
  levelsTitle: (l) => l.jaLevels,
  home: (_) => const JapaneseScripts(),
  parseRoadmap: JapaneseRoadmap.fromJson,
  lessonRoute: 'lessons/:lesson',
  lesson: (ids) => JapaneseLessonPage(id: ids['lesson']!),
  practice: (id) => JapanesePracticePage(id: id),
  review: (_) => const JapaneseReviewPage(),
  tabs: [
    CenterSection(
      slug: 'roadmap',
      label: (l) => l.sectionRoadmap,
      about: (l) => l.jaRoadmapAbout,
      icon: AppIcons.roadmap,
      selectedIcon: AppIcons.roadmapFilled,
      body: (_) => const JapaneseRoadmapView(),
      detail: (id) => JapaneseRoadmapView(stageId: id),
    ),
    CenterSection(
      slug: 'writing',
      label: (l) => l.jaScriptGroup,
      about: (l) => l.jaScriptHouse,
      icon: AppIcons.brush,
      selectedIcon: AppIcons.brushFilled,
      body: (_) => const JapaneseScripts(),
    ),
  ],
  more: [
    for (final script in JapaneseScript.values)
      CenterSection(
        slug: script.name,
        label: (_) => script.label,
        about: (l) => _about(l, script),
        glyph: script.sample,
        group: (l) => l.jaScriptGroup,
        open: (context) => _practise(context, script),
      ),
    CenterSection(
      slug: 'grammar',
      label: (l) => l.sectionGrammar,
      about: (l) => l.jaGrammarAbout,
      icon: AppIcons.grammarText,
      body: (_) => const JapaneseGrammarList(),
      detail: (id) => JapanesePointView(id: id),
    ),
    CenterSection(
      slug: 'vocabulary',
      label: (l) => l.sectionVocabulary,
      about: (l) => l.jaVocabularyAbout,
      icon: AppIcons.cards,
      body: (_) => const JapaneseVocabularyList(),
      detail: (id) => JapaneseWordView(id: id),
    ),
    CenterSection(
      slug: 'skills',
      label: (l) => l.sectionSkills,
      about: (l) => l.cjkSkillsAbout,
      icon: AppIcons.listening,
    ),
  ],
);

String _about(AppLocalizations l, JapaneseScript script) => switch (script) {
  JapaneseScript.hiragana => l.jaHiraganaAbout,
  JapaneseScript.katakana => l.jaKatakanaAbout,
  JapaneseScript.kanji => l.jaKanjiAbout,
};

/// Opens the writing practice that already exists for [script].
void _practise(BuildContext context, JapaneseScript script) =>
    script == JapaneseScript.kanji
    ? context.push(RouteNames.japaneseKanjiList)
    : context.push(
        RouteNames.japaneseTracing,
        extra: CharacterTracingArgs(script: script),
      );

/// The three scripts, each opening its writing practice.
class JapaneseScripts extends StatelessWidget {
  const JapaneseScripts({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CenterCard(
      title: l10n.jaScriptHouse,
      children: [
        TileGrid(
          columns: 1,
          tiles: [
            for (final script in JapaneseScript.values)
              CenterTile(
                badge: Text(
                  script.sample,
                  locale: const Locale('ja'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                title: script.label,
                about: _about(l10n, script),
                onTap: () => _practise(context, script),
              ),
          ],
        ),
      ],
    );
  }
}
