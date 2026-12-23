import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../config/router/app_router.dart';
import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/session/current_user.dart';
import '../../../../core/session/language_cubit.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/brand_theme.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/pressable_3d.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../catalog/domain/entities/learning_language.dart';
import '../../../catalog/domain/entities/learning_skill.dart';

/// Home tab root, styled as an "Overview" dashboard: a greeting hero, the
/// study-language picker, and the skill tracks for the selected language.
///
/// Owns the language picker that drives the app-wide [LanguageCubit] (shared
/// with the vocabulary deck filter). Picking a language highlights it here and
/// reveals its skill tracks; tapping a skill drills into the pages of the
/// selected language.
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConstants.appName,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        actions: [
          IconButton(
            tooltip: l10n.homeNotifications,
            icon: const Icon(AppIcons.notifications),
            onPressed: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text(l10n.homeNoNotifications),
                ),
              ),
          ),
        ],
      ),
      body: BlocBuilder<LanguageCubit, LearningLanguage?>(
        builder: (context, language) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const _HeroBanner(),
              const SizedBox(height: 28),
              _SectionHeader(l10n.homeChooseLanguage),
              const SizedBox(height: 12),
              _LanguageRow(selected: language),
              BrandTheme(
                languageCode: language?.code,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (language != null) ...[
                      const SizedBox(height: 20),
                      _LearningPathCard(language: language),
                    ],
                    const SizedBox(height: 28),
                    _SkillsSection(language: language),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

/// Purple hero with the three mascots and a quick-practice call to action.
class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = Brand.common.light;
    final l10n = AppLocalizations.of(context);
    final name = getIt<CurrentUser>().value?.displayName;
    // Stays purple in dark mode, like the approved mockup.
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: theme.brightness == Brightness.light
            ? colors.primary
            : theme.colorScheme.primaryContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name == null
                        ? l10n.homeGreetingGuest
                        : l10n.homeGreeting(name),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.push(RouteNames.practice),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.onPrimary,
                      foregroundColor: colors.text,
                    ),
                    child: Text(l10n.homePractise),
                  ),
                ],
              ),
            ),
            CustomPaint(
              painter: _HillPainter(Colors.white.withValues(alpha: 0.1)),
              // The mascots stand on the bottom edge, which crops their feet.
              child: const SizedBox(
                height: 92,
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Mascot(languageCode: 'en', size: 92),
                    Mascot(languageCode: 'ja', size: 92),
                    Mascot(languageCode: 'zh', size: 92),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HillPainter extends CustomPainter {
  const _HillPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawOval(
    Rect.fromLTWH(
      -size.width * 0.1,
      size.height * 0.35,
      size.width * 1.2,
      size.height * 1.6,
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_HillPainter oldDelegate) => oldDelegate.color != color;
}

/// The study-language picker chips. Tapping one drives [LanguageCubit] (shared
/// with the vocabulary deck filter) and reveals its skill tracks below.
class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.selected});

  final LearningLanguage? selected;

  @override
  Widget build(BuildContext context) {
    final languages = getIt<List<LearningLanguage>>();
    return Row(
      children: [
        for (final language in languages) ...[
          Expanded(
            child: _LanguageChip(
              language: language,
              selected: language == selected,
              onTap: () => context.read<LanguageCubit>().select(language),
            ),
          ),
          if (language != languages.last) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

/// A language card: mascot on the language's brand color, name below. The
/// chosen card gets a brand-colored outline and a check mark.
class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final LearningLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = Brand.forLanguage(language.code);
    final colors = brand.of(theme.brightness);
    final light = theme.brightness == Brightness.light;
    return Semantics(
      selected: selected,
      button: true,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected ? colors.text : scheme.outlineVariant,
            width: selected ? 3 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              Container(
                height: 84,
                width: double.infinity,
                color: light ? colors.primary : colors.soft,
                alignment: Alignment.bottomCenter,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(
                          alpha: light ? 0.45 : 0.12,
                        ),
                      ),
                    ),
                    Mascot(languageCode: language.code, size: 72),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 12),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[
                            Icon(AppIcons.check, size: 16, color: colors.text),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            language.labelVi,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: selected ? colors.text : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      language.nativeName,
                      locale: Locale(language.code),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card on the overview dashboard that leads to the gamified learning path.
class _LearningPathCard extends StatelessWidget {
  const _LearningPathCard({required this.language});

  final LearningLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Pressable3D(
      color: scheme.primary,
      darkColor: Color.lerp(scheme.primary, Colors.black, 0.22)!,
      lift: 5,
      borderRadius: BorderRadius.circular(20),
      onTap: () => context.push(
        RouteNames.learningPath,
        extra: LearningPathPageArgs(language: language),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.onPrimary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text('🗺️', style: TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homePath,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.homePathSubtitle(language.labelVi),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              color: scheme.onPrimary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

extension on LearningSkill {
  String blurb(AppLocalizations l10n) => switch (code) {
    'grammar' => l10n.skillGrammarHint,
    'vocabulary' => l10n.skillVocabularyHint,
    'listeningSpeaking' => l10n.skillListeningSpeakingHint,
    'reading' => l10n.skillReadingHint,
    'writing' => l10n.skillWritingHint,
    _ => '',
  };
}

/// The skill-track grid. Reacts to the selected [language]: shows a prompt when
/// none is chosen yet, otherwise a 2-column grid of skill cards.
class _SkillsSection extends StatelessWidget {
  const _SkillsSection({required this.language});

  final LearningLanguage? language;

  @override
  Widget build(BuildContext context) {
    final lang = language;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          lang == null ? l10n.homeSkills : l10n.homeSkillsFor(lang.labelVi),
        ),
        const SizedBox(height: 12),
        if (lang == null)
          const _ChooseLanguageHint()
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 12.0;
              final itemWidth = (constraints.maxWidth - spacing) / 2;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final skill in getIt<List<LearningSkill>>())
                    SizedBox(
                      width: itemWidth,
                      child: _SkillCard(skill: skill, language: lang),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _ChooseLanguageHint extends StatelessWidget {
  const _ChooseLanguageHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(AppIcons.tap, size: 40, color: scheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).homeChooseLanguageHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.skill, required this.language});

  final LearningSkill skill;
  final LearningLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.onPrimaryContainer;
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openTopics(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  AppIcons.byKey(skill.iconKey),
                  color: accent,
                  size: 24,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                skill.label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                skill.blurb(l10n),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    l10n.homeStart,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(AppIcons.arrowForward, size: 16, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openTopics(BuildContext context) {
    switch (language.code) {
      case 'en':
        context.push(
          RouteNames.englishTopics,
          extra: EnglishTopicsPageArgs(skill: skill),
        );
      case 'ja':
        context.push(
          RouteNames.japaneseTopics,
          extra: JapaneseTopicsPageArgs(skill: skill),
        );
      // Only the handwriting trial exists for Chinese so far.
      case 'zh' when skill.code == 'writing':
        context.push(RouteNames.chineseTracing);
      default:
        AppToast.info(context, AppLocalizations.of(context).contentComingSoon);
    }
  }
}
