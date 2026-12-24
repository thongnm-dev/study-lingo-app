import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/session/language_names.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/enrollment.dart';
import '../../../account/presentation/bloc/account_cubit.dart';
import '../center_menu.dart';
import '../center_shell.dart';
import '../widgets/levels_card.dart';

/// Home of a language center: a shared frame around the part that each
/// language defines itself.
class CenterHomePage extends StatelessWidget {
  const CenterHomePage({super.key, required this.menu});

  final CenterMenu menu;

  @override
  Widget build(BuildContext context) {
    final enrollment = context.watch<AccountCubit>().state.enrollment(
      menu.lang,
    );
    // Gone for a moment when the user signs out from here.
    if (enrollment == null) return const Scaffold();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(RouteNames.overview);
      },
      child: Scaffold(
        appBar: CenterAppBar(lang: menu.lang),
        body: PageBody(
          children: [
            _Hero(enrollment: enrollment),
            const SizedBox(height: 16),
            menu.home(context),
            const SizedBox(height: 10),
            LevelsCard(menu: menu, enrollment: enrollment),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.enrollment});

  final Enrollment enrollment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final lang = enrollment.lang;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.centerHeadline(l10n.languageName(lang), enrollment.level),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.onHeroColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.centerFirstLesson(enrollment.dailyMinutes),
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.onHeroColor),
        ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.surfaceContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
          ),
          onPressed: () => context.push(RouteNames.goal(lang)),
          child: Text(l10n.goalChange),
        ),
      ],
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ColoredBox(
        color: theme.heroColor,
        child: LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth >= 520
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: text,
                      ),
                    ),
                    MascotHalo(languageCode: lang, size: 180),
                    const SizedBox(width: 24),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                      child: text,
                    ),
                    // The mascot stands on the bottom edge.
                    ClipRect(
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: 0.9,
                        child: MascotHalo(languageCode: lang, size: 170),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
