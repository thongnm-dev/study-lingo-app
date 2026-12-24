import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/route_names.dart';
import '../../../core/constants/app_icons.dart';
import '../../../l10n/app_localizations.dart';
import '../../center/presentation/center_menu.dart';
import '../../center/presentation/widgets/center_tiles.dart';
import '../study/chinese_library.dart';
import '../study/chinese_pages.dart';
import '../study/chinese_study.dart';

/// Chinese center: tones are the way in, characters come second.
final chineseCenter = CenterMenu(
  lang: 'zh',
  levelsTitle: (l) => l.zhLevels,
  home: (_) => const ChineseTones(),
  parseRoadmap: ChineseRoadmap.fromJson,
  lessonRoute: 'units/:text/steps/:step',
  lesson: (ids) =>
      ChineseLessonPage(textId: ids['text']!, stepId: ids['step']!),
  practice: (id) => ChinesePracticePage(id: id),
  review: (_) => const ChineseReviewPage(),
  tabs: [
    CenterSection(
      slug: 'roadmap',
      label: (l) => l.sectionRoadmap,
      about: (l) => l.zhRoadmapAbout,
      icon: AppIcons.roadmap,
      selectedIcon: AppIcons.roadmapFilled,
      body: (_) => const ChineseRoadmapView(),
      detail: (id) => ChineseTextView(id: id),
    ),
    CenterSection(
      slug: 'sound-script',
      label: (l) => l.zhSoundGroup,
      about: (l) => l.zhSoundAbout,
      icon: AppIcons.sound,
      selectedIcon: AppIcons.soundFilled,
      body: (_) => const _SoundAndScript(),
    ),
  ],
  more: [
    ..._soundSections,
    CenterSection(
      slug: 'vocabulary',
      label: (l) => l.sectionVocabulary,
      about: (l) => l.zhVocabularyAbout,
      icon: AppIcons.cards,
      body: (_) => const ChineseVocabularyList(),
      detail: (id) => ChineseWordView(id: id),
    ),
    CenterSection(
      slug: 'grammar',
      label: (l) => l.sectionGrammar,
      about: (l) => l.zhGrammarAbout,
      icon: AppIcons.grammarText,
      body: (_) => const ChineseGrammarList(),
      detail: (id) => ChinesePointView(id: id),
    ),
    CenterSection(
      slug: 'skills',
      label: (l) => l.sectionSkills,
      about: (l) => l.cjkSkillsAbout,
      icon: AppIcons.listening,
    ),
  ],
);

final _soundSections = [
  CenterSection(
    slug: 'pinyin',
    label: (l) => l.zhPinyin,
    about: (l) => l.zhPinyinAbout,
    glyph: 'ā',
    group: (l) => l.zhSoundGroup,
  ),
  CenterSection(
    slug: 'tones',
    label: (l) => l.zhTones,
    about: (l) => l.zhTonesAbout,
    icon: AppIcons.tones,
    group: (l) => l.zhSoundGroup,
  ),
  CenterSection(
    slug: 'hanzi',
    label: (l) => l.zhHanzi,
    about: (l) => l.zhHanziAbout,
    glyph: '字',
    group: (l) => l.zhSoundGroup,
    open: (context) => context.push(RouteNames.chineseTracing),
  ),
];

/// The way into Pinyin, tones and characters.
class _SoundAndScript extends StatelessWidget {
  const _SoundAndScript();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TileGrid(
      columns: 1,
      tiles: [
        for (final section in _soundSections)
          CenterTile(
            badge: section.glyph == null
                ? Icon(section.icon)
                : Text(
                    section.glyph!,
                    locale: const Locale('zh'),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
            title: section.label(l10n),
            about: section.about(l10n),
            onTap: () => chineseCenter.openSection(context, section),
          ),
      ],
    );
  }
}

/// The four tones of "ma", drawn as pitch curves.
class ChineseTones extends StatelessWidget {
  const ChineseTones({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CenterCard(
      title: l10n.zhTonesTitle,
      intro: l10n.zhTonesIntro,
      children: [
        TileGrid(
          columns: 2,
          tiles: [
            for (final (i, (sample, shape)) in [
              ('mā', l10n.zhTone1),
              ('má', l10n.zhTone2),
              ('mǎ', l10n.zhTone3),
              ('mà', l10n.zhTone4),
            ].indexed)
              _ToneTile(tone: i + 1, sample: sample, shape: shape),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(RouteNames.centerSection('zh', 'tones')),
          child: Text(l10n.zhTonesOpen),
        ),
      ],
    );
  }
}

class _ToneTile extends StatelessWidget {
  const _ToneTile({
    required this.tone,
    required this.sample,
    required this.shape,
  });

  final int tone;
  final String sample;
  final String shape;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).zhTone(tone),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 100 / 60,
            child: CustomPaint(
              painter: _TonePainter(
                tone,
                curve: theme.colorScheme.onPrimaryContainer,
                line: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$sample ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text: shape,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws a tone on the five pitch lines, in a 100 by 60 space.
class _TonePainter extends CustomPainter {
  const _TonePainter(this.tone, {required this.curve, required this.line});

  final int tone;
  final Color curve;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 60);
    for (var y = 10.0; y <= 50; y += 10) {
      canvas.drawLine(Offset(0, y), Offset(100, y), Paint()..color = line);
    }
    final path = switch (tone) {
      1 =>
        Path()
          ..moveTo(6, 10)
          ..lineTo(94, 10),
      2 =>
        Path()
          ..moveTo(6, 30)
          ..quadraticBezierTo(50, 28, 94, 10),
      3 =>
        Path()
          ..moveTo(6, 40)
          ..quadraticBezierTo(36, 62, 56, 44)
          ..quadraticBezierTo(76, 26, 94, 20),
      _ =>
        Path()
          ..moveTo(6, 10)
          ..quadraticBezierTo(60, 20, 94, 50),
    };
    canvas.drawPath(
      path,
      Paint()
        ..color = curve
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_TonePainter old) =>
      old.tone != tone || old.curve != curve || old.line != line;
}
