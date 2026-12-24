import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/route_names.dart';
import '../../../core/constants/app_icons.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/presentation/pages/lesson_player.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import '../../learning/presentation/widgets/study_view.dart';
import '../../learning/presentation/widgets/unit_widgets.dart';
import 'english_study.dart';

/// The path by chapters. With [chapterId], only that one.
class EnglishRoadmapView extends StatelessWidget {
  const EnglishRoadmapView({super.key, this.chapterId});

  final String? chapterId;

  @override
  Widget build(BuildContext context) => StudyView<EnglishRoadmap>(
    lang: 'en',
    path: '/roadmap',
    parse: EnglishRoadmap.fromJson,
    builder: (context, roadmap) {
      final l10n = AppLocalizations.of(context);
      final shown = [
        for (final (i, chapter) in roadmap.chapters.indexed)
          if (chapterId == null || chapter.id == chapterId) (i, chapter),
      ];
      if (shown.isEmpty) return StudyEmpty(lang: 'en', gone: chapterId != null);
      return Column(
        children: [
          for (final (i, chapter) in shown)
            GroupCard(
              children: [
                GroupHead(
                  group: chapter,
                  eyebrow: l10n.enChapter(i + 1),
                  onOpen: chapterId != null
                      ? null
                      : () => context.go(
                          RouteNames.centerSection(
                            'en',
                            'roadmap/${chapter.id}',
                          ),
                        ),
                ),
                if (chapter.lessons.isEmpty) StudySoon(l10n.studySoon),
                for (final lesson in chapter.lessons) _lesson(l10n, lesson),
              ],
            ),
        ],
      );
    },
  );
}

Widget _lesson(AppLocalizations l10n, EnglishUnit lesson) =>
    UnitTile(unit: lesson, kind: lesson.type.label(l10n), path: lesson.path);

typedef EnglishSkill = ({
  EnglishLessonType type,
  IconData icon,
  String name,
  String about,
});

List<EnglishSkill> englishSkills(AppLocalizations l10n) => [
  for (final (type, icon, about) in [
    (EnglishLessonType.listening, AppIcons.listening, l10n.enListeningAbout),
    (EnglishLessonType.speaking, AppIcons.microphone, l10n.enSpeakingAbout),
    (EnglishLessonType.reading, AppIcons.reading, l10n.enReadingAbout),
    (EnglishLessonType.writing, AppIcons.writing, l10n.enWritingAbout),
  ])
    (type: type, icon: icon, name: type.label(l10n), about: about),
];

/// Lessons of the path by skill. Opened from the home page, it scrolls to the
/// skill that was tapped.
class EnglishSkillsView extends StatefulWidget {
  const EnglishSkillsView({super.key});

  @override
  State<EnglishSkillsView> createState() => _EnglishSkillsViewState();
}

class _EnglishSkillsViewState extends State<EnglishSkillsView> {
  final _target = GlobalKey();
  bool _scrolled = false;

  void _scrollOnce() {
    if (_scrolled) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_target.currentContext case final target?) {
        Scrollable.ensureVisible(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chosen = GoRouterState.of(context).uri.queryParameters['skill'];
    return StudyView<EnglishRoadmap>(
      lang: 'en',
      path: '/roadmap',
      parse: EnglishRoadmap.fromJson,
      builder: (context, roadmap) {
        _scrollOnce();
        final l10n = AppLocalizations.of(context);
        final theme = Theme.of(context);
        return Column(
          children: [
            for (final skill in englishSkills(l10n))
              GroupCard(
                key: skill.type.name == chosen ? _target : null,
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    leading: Icon(
                      skill.icon,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    title: Text(skill.name, style: theme.textTheme.titleLarge),
                    subtitle: Text(skill.about),
                  ),
                  ...switch ([
                    for (final chapter in roadmap.chapters)
                      for (final lesson in chapter.lessons)
                        if (lesson.type == skill.type) _lesson(l10n, lesson),
                  ]) {
                    [] => [StudySoon(l10n.enSkillSoon)],
                    final lessons => lessons,
                  },
                ],
              ),
          ],
        );
      },
    );
  }
}

class EnglishLessonPage extends StatelessWidget {
  const EnglishLessonPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => LessonPlayerPage<EnglishLesson>(
    lang: 'en',
    unitId: id,
    parse: EnglishLesson.fromJson,
    parseRoadmap: EnglishRoadmap.fromJson,
    cards: _cards,
    spans: (_, text) => [TextSpan(text: text)],
    backPath: RouteNames.centerSection('en', 'roadmap'),
  );

  static List<LessonCard> _cards(AppLocalizations l10n, EnglishLesson lesson) =>
      [
        for (final v in lesson.vocab)
          LessonCard(
            id: v.id,
            builder: (_) => CardBody(
              kind: l10n.studyNewWord,
              title: v.word,
              audio: v.audio,
              children: [
                Facts([
                  (l10n.enIpaUs, v.ipaUs),
                  (l10n.enIpaUk, v.ipaUk == v.ipaUs ? '' : v.ipaUk),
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
              kind: l10n.sectionGrammar,
              title: g.title,
              children: [
                Explanation(g.usage),
                Formula(g.formula),
                Explanation(g.explanation),
                Examples(g.examples),
                Mistakes(g.mistakes),
              ],
            ),
          ),
      ];
}
