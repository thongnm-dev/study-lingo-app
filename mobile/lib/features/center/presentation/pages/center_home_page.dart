import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../core/session/language_names.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/enrollment.dart';
import '../../../account/presentation/bloc/account_cubit.dart';
import '../../../learning/domain/entities/unit.dart';
import '../../../learning/presentation/bloc/study_cubit.dart';
import '../../../learning/presentation/bloc/sync_cubit.dart';
import '../../../learning/presentation/widgets/review_card.dart';
import '../../../learning/presentation/widgets/sync_banner.dart';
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
    return BlocProvider(
      create: (_) => StudyCubit<Roadmap>(
        getIt(),
        getIt(),
        lang: menu.lang,
        path: '/roadmap',
        parse: menu.parseRoadmap,
      )..load(),
      child: BlocListener<SyncCubit, SyncState>(
        listenWhen: (a, b) => a.revision != b.revision,
        listener: (context, _) => context.read<StudyCubit<Roadmap>>().load(),
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.go(RouteNames.overview);
          },
          child: Scaffold(
            appBar: CenterAppBar(lang: menu.lang),
            body: PageBody(
              children: [
                const SyncBanner(),
                _Hero(enrollment: enrollment),
                const SizedBox(height: 16),
                ReviewCard(lang: menu.lang, onlyDue: true),
                menu.home(context),
                const SizedBox(height: 10),
                BlocBuilder<StudyCubit<Roadmap>, StudyState<Roadmap>>(
                  builder: (_, state) => LevelsCard(
                    menu: menu,
                    enrollment: enrollment,
                    progress: state.data?.progress,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The language and what to study next, with the button that starts it.
class _Hero extends StatelessWidget {
  const _Hero({required this.enrollment});

  final Enrollment enrollment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final lang = enrollment.lang;
    final cubit = context.watch<StudyCubit<Roadmap>>();
    final StudyState(data: roadmap, :error) = cubit.state;
    final next = roadmap?.next(l10n);
    final (title, detail) = switch (next) {
      final next? => (next.title, next.detail),
      _ when error != null => (l10n.centerLoadFailed, error.message),
      _ when roadmap == null => (l10n.centerLoading, ''),
      _ when roadmap.progress.total > 0 => (
        l10n.centerAllDone,
        l10n.centerAllDoneBody,
      ),
      _ => (l10n.centerNoLessons, l10n.centerNoLessonsBody),
    };
    final body = theme.textTheme.bodyLarge?.copyWith(color: theme.onHeroColor);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.centerHeadline(l10n.languageName(lang), enrollment.level),
          style: body,
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.onHeroColor,
          ),
        ),
        if (detail.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(detail, style: body),
        ],
        if (roadmap != null || error != null) ...[
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.surfaceContainer,
              foregroundColor: theme.colorScheme.onPrimaryContainer,
            ),
            onPressed: error != null
                ? context.read<SyncCubit>().changed
                : next != null
                ? () => context.push(next.path)
                : () => context.go(RouteNames.centerSection(lang, 'roadmap')),
            child: Text(
              error != null
                  ? l10n.retry
                  : next == null
                  ? l10n.centerOpenRoadmap
                  : next.started
                  ? l10n.centerContinue
                  : l10n.centerStart,
            ),
          ),
        ],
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
              // The mascot takes a corner, so what to learn stays in sight.
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                        child: text,
                      ),
                    ),
                    MascotHalo(languageCode: lang, size: 112),
                    const SizedBox(width: 8),
                  ],
                ),
        ),
      ),
    );
  }
}
