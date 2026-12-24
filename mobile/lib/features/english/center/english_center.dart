import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/route_names.dart';
import '../../../core/constants/app_icons.dart';
import '../../../l10n/app_localizations.dart';
import '../../center/presentation/center_menu.dart';
import '../../center/presentation/widgets/center_tiles.dart';

/// English center: four equal skills are the way in.
final englishCenter = CenterMenu(
  lang: 'en',
  levelsTitle: (l) => l.enLevels,
  home: (_) => const EnglishHome(),
  tabs: [
    CenterSection(
      slug: 'roadmap',
      label: (l) => l.sectionRoadmap,
      about: (l) => l.enRoadmapAbout,
      icon: AppIcons.roadmap,
      selectedIcon: AppIcons.roadmapFilled,
    ),
    CenterSection(
      slug: 'skills',
      label: (l) => l.sectionSkills,
      about: (l) => l.enSkillsAbout,
      icon: AppIcons.skills,
      selectedIcon: AppIcons.skillsFilled,
    ),
  ],
  more: [
    CenterSection(
      slug: 'grammar',
      label: (l) => l.sectionGrammar,
      about: (l) => l.enGrammarAbout,
      icon: AppIcons.grammarText,
    ),
    CenterSection(
      slug: 'vocabulary',
      label: (l) => l.sectionVocabulary,
      about: (l) => l.enVocabularyAbout,
      icon: AppIcons.cards,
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
            for (final (icon, name, about) in [
              (AppIcons.listening, l10n.skillListening, l10n.enListeningAbout),
              (AppIcons.microphone, l10n.skillSpeaking, l10n.enSpeakingAbout),
              (AppIcons.reading, l10n.skillReading, l10n.enReadingAbout),
              (AppIcons.writing, l10n.skillWriting, l10n.enWritingAbout),
            ])
              CenterTile(badge: Icon(icon), title: name, about: about),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(RouteNames.centerSection('en', 'skills')),
          child: Text(l10n.enSkillsOpen),
        ),
      ],
    );
  }
}
