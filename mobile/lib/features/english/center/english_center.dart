import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/route_names.dart';
import '../../../core/constants/app_icons.dart';
import '../../../l10n/app_localizations.dart';
import '../../center/presentation/center_menu.dart';
import '../../center/presentation/widgets/center_tiles.dart';
import '../study/english_library.dart';
import '../study/english_pages.dart';
import '../study/english_study.dart';

/// English center: four equal skills are the way in.
final englishCenter = CenterMenu(
  lang: 'en',
  levelsTitle: (l) => l.enLevels,
  home: (_) => const EnglishHome(),
  parseRoadmap: EnglishRoadmap.fromJson,
  lessonRoute: 'lessons/:lesson',
  lesson: (ids) => EnglishLessonPage(id: ids['lesson']!),
  practice: (id) => EnglishPracticePage(id: id),
  review: (_) => const EnglishReviewPage(),
  tabs: [
    CenterSection(
      slug: 'roadmap',
      label: (l) => l.sectionRoadmap,
      about: (l) => l.enRoadmapAbout,
      icon: AppIcons.roadmap,
      selectedIcon: AppIcons.roadmapFilled,
      body: (_) => const EnglishRoadmapView(),
      detail: (id) => EnglishRoadmapView(chapterId: id),
    ),
    CenterSection(
      slug: 'skills',
      label: (l) => l.sectionSkills,
      about: (l) => l.enSkillsAbout,
      icon: AppIcons.skills,
      selectedIcon: AppIcons.skillsFilled,
      body: (_) => const EnglishSkillsView(),
    ),
  ],
  more: [
    CenterSection(
      slug: 'grammar',
      label: (l) => l.sectionGrammar,
      about: (l) => l.enGrammarAbout,
      icon: AppIcons.grammarText,
      body: (_) => const EnglishGrammarList(),
      detail: (id) => EnglishPointView(id: id),
    ),
    CenterSection(
      slug: 'vocabulary',
      label: (l) => l.sectionVocabulary,
      about: (l) => l.enVocabularyAbout,
      icon: AppIcons.cards,
      body: (_) => const EnglishVocabularyList(),
      detail: (id) => EnglishWordView(id: id),
    ),
  ],
);

class EnglishHome extends StatelessWidget {
  const EnglishHome({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CenterCard(
      title: l10n.enSkillsTitle,
      children: [
        TileGrid(
          columns: 2,
          tiles: [
            for (final skill in englishSkills(l10n))
              CenterTile(
                badge: Icon(skill.icon),
                title: skill.name,
                about: skill.about,
                onTap: () => context.go(
                  '${RouteNames.centerSection('en', 'skills')}'
                  '?skill=${skill.type.name}',
                ),
              ),
          ],
        ),
      ],
    );
  }
}
