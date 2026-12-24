import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/enrollment.dart';
import '../../../account/domain/repositories/account_repository.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../learning/domain/entities/unit.dart';
import '../center_menu.dart';

enum _LevelState { done, here, locked }

/// All levels of the language and where the user starts.
class LevelsCard extends StatefulWidget {
  const LevelsCard({
    super.key,
    required this.menu,
    required this.enrollment,
    this.progress,
  });

  final CenterMenu menu;
  final Enrollment enrollment;

  /// In the current level. Null until loaded.
  final Progress? progress;

  @override
  State<LevelsCard> createState() => _LevelsCardState();
}

class _LevelsCardState extends State<LevelsCard> {
  late Future<List<String>> _levels = _load();

  Future<List<String>> _load() =>
      getIt<AccountRepository>().levels(widget.menu.lang);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                widget.menu.levelsTitle(l10n),
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder(
              future: _levels,
              builder: (context, snapshot) => switch (snapshot) {
                AsyncSnapshot(data: final levels?) => _steps(l10n, levels),
                AsyncSnapshot(:final AuthException error) => ErrorRetryView(
                  languageCode: widget.menu.lang,
                  message: error.message,
                  onRetry: () => setState(() {
                    _levels = _load();
                  }),
                ),
                _ => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: SkeletonList(heights: [88]),
                ),
              },
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                children: [
                  TextButton(
                    onPressed: () => context.go(
                      RouteNames.centerSection(widget.menu.lang, 'roadmap'),
                    ),
                    child: Text(l10n.centerOpenRoadmap),
                  ),
                  TextButton(
                    onPressed: () =>
                        context.push(RouteNames.goal(widget.menu.lang)),
                    child: Text(l10n.goalChange),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _steps(AppLocalizations l10n, List<String> levels) {
    final e = widget.enrollment;
    final kanaFirst = e.lang == 'ja' && !e.knowsKana;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (e.lang == 'ja')
            _Step(
              name: 'Kana',
              state: kanaFirst ? _LevelState.here : _LevelState.done,
              note: kanaFirst ? l10n.levelHere : l10n.levelKnown,
            ),
          for (final level in levels)
            if (level == e.level && !kanaFirst)
              _Step(
                name: level,
                state: _LevelState.here,
                note: switch (widget.progress) {
                  Progress(:final done, :final ratio) when done > 0 =>
                    l10n.levelProgress((ratio * 100).round()),
                  _ => l10n.levelHere,
                },
              )
            else
              _Step(
                name: level,
                state: _LevelState.locked,
                note: level == e.level ? l10n.levelAfterKana : l10n.levelSoon,
              ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.name, required this.state, required this.note});

  final String name;
  final _LevelState state;
  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locked = state == _LevelState.locked;
    return MergeSemantics(
      child: SizedBox(
        width: MediaQuery.textScalerOf(context).scale(92),
        child: Column(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: locked ? scheme.outlineVariant : scheme.primary,
              foregroundColor: locked
                  ? scheme.onSurfaceVariant
                  : scheme.onPrimary,
              child: Icon(switch (state) {
                _LevelState.done => AppIcons.check,
                _LevelState.here => AppIcons.play,
                _LevelState.locked => AppIcons.lock,
              }, size: 18),
            ),
            const SizedBox(height: 8),
            Text(name, style: theme.textTheme.titleSmall),
            Text(
              note,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
