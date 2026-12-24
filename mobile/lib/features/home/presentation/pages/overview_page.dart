import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/session/language_names.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/brand_theme.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/enrollment.dart';
import '../../../account/presentation/bloc/account_cubit.dart';
import '../../../learning/presentation/widgets/sync_banner.dart';

/// Overview tab: today's total goal and the way into each language center,
/// last opened first. Progress appears here once there are lessons.
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<AccountCubit>();
    final state = cubit.state;
    final account = state.account;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConstants.appName,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
      body: switch (state) {
        AccountState(:final errorMessage?) => ErrorRetryView(
          message: errorMessage,
          onRetry: cubit.load,
        ),
        _ when account == null => const PageBody(
          maxWidth: 960,
          children: [
            SkeletonList(heights: [220, 230, 230]),
          ],
        ),
        _ => RefreshIndicator(
          onRefresh: cubit.load,
          child: PageBody(
            maxWidth: 960,
            children: state.enrollments.isEmpty
                ? [
                    MessageView(
                      title: l10n.overviewEmptyTitle,
                      message: l10n.overviewEmptyBody,
                      actionLabel: l10n.overviewChooseLanguage,
                      onAction: () => context.push(RouteNames.chooseLanguage),
                    ),
                  ]
                : [
                    const SyncBanner(),
                    _Hero(
                      name: account.hasName ? account.displayName : null,
                      enrollments: state.enrollments,
                    ),
                    const SizedBox(height: 16),
                    _Languages(enrollments: state.enrollments),
                  ],
          ),
        ),
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.name, required this.enrollments});

  /// Null until the user has said how to call them.
  final String? name;
  final List<Enrollment> enrollments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final minutes = enrollments.fold(0, (sum, e) => sum + e.dailyMinutes);
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ColoredBox(
        color: theme.heroColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    switch (name) {
                      final name? => l10n.overviewGreeting(name, minutes),
                      null => l10n.overviewGreetingNoName(minutes),
                    },
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.onHeroColor,
                    ),
                  ),
                  if (enrollments.length > 1) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.overviewGoalTotal(enrollments.length),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.onHeroColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const MascotTrio(size: 104),
          ],
        ),
      ),
    );
  }
}

/// The last opened language on its own row, the others side by side. All in
/// one row on tablets.
class _Languages extends StatelessWidget {
  const _Languages({required this.enrollments});

  final List<Enrollment> enrollments;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final (i, e) in enrollments.indexed)
        BrandTheme(
          languageCode: e.lang,
          child: _LanguageCard(enrollment: e, large: i == 0),
        ),
      if (enrollments.length < learningLanguages.length) const _AddLanguage(),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        return Column(
          children: [
            for (final row in [
              if (wide) cards else ...[cards.take(1), cards.skip(1)],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, card) in row.indexed) ...[
                        if (i > 0) const SizedBox(width: 12),
                        Expanded(child: card),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.enrollment, required this.large});

  final Enrollment enrollment;
  final bool large;

  static const _samples = {'en': 'Aa', 'ja': 'あ', 'zh': '中'};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final lang = enrollment.lang;
    void open() => context.go(RouteNames.center(lang));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 104,
              color: theme.heroColor,
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: ExcludeSemantics(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomLeft,
                        child: Text(
                          _samples[lang]!,
                          locale: Locale(lang),
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: large ? 52 : 38,
                            fontWeight: FontWeight.w700,
                            color: theme.onHeroColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  MascotHalo(languageCode: lang, size: 94),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.languageName(lang),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.enrollmentSummary(
                        enrollment.level,
                        enrollment.dailyMinutes,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: open, child: Text(l10n.goalEnter)),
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

class _AddLanguage extends StatelessWidget {
  const _AddLanguage();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 88),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: () => context.push(RouteNames.chooseLanguage),
      icon: const Icon(AppIcons.add),
      label: Text(AppLocalizations.of(context).addLanguage),
    ),
  );
}
