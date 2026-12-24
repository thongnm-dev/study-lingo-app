import 'package:flutter/widgets.dart';

import '../../../core/constants/app_icons.dart';
import '../../center/presentation/center_menu.dart';
import '../study/japanese_library.dart';
import '../study/japanese_pages.dart';
import '../study/japanese_study.dart';
import '../writing/domain/entities/japanese_script.dart';
import '../writing/presentation/pages/kana_pages.dart';
import '../writing/presentation/pages/kana_test_page.dart';
import '../writing/presentation/pages/kanji_pages.dart';
import '../writing/presentation/pages/script_review_page.dart';
import '../writing/presentation/pages/writing_home.dart';
import '../writing/presentation/pages/writing_practice_page.dart';

/// Japanese center: the three scripts are the way in.
final japaneseCenter = CenterMenu(
  lang: 'ja',
  levelsTitle: (l) => l.jaLevels,
  home: (_) => const Column(
    children: [ScriptReviewCard(onlyDue: true), JapaneseScripts()],
  ),
  parseRoadmap: JapaneseRoadmap.fromJson,
  lessonRoute: 'lessons/:lesson',
  lesson: (ids) => JapaneseLessonPage(id: ids['lesson']!),
  practice: (id) => JapanesePracticePage(id: id),
  review: (_) => const JapaneseReviewPage(),
  exercises: {
    'writing/review': (_) => const ScriptReviewPage(),
    'writing/test': (_) => const KanaTestPage(),
    for (final script in JapaneseScript.values)
      '${script.name}/practice': (query) =>
          WritingPracticePage(script: script, chars: query['chars'] ?? ''),
  },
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
      body: (_) => const WritingHome(),
    ),
  ],
  more: [
    for (final script in JapaneseScript.values)
      CenterSection(
        slug: script.name,
        label: (_) => script.label,
        about: (l) => l.jaScriptHouse,
        glyph: script.sample,
        group: (l) => l.jaScriptGroup,
        body: (_) => script == JapaneseScript.kanji
            ? const KanjiList()
            : KanaChart(script: script),
        detail: (symbol) => script == JapaneseScript.kanji
            ? KanjiDetail(symbol: symbol)
            : KanaDetail(script: script, symbol: symbol),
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
