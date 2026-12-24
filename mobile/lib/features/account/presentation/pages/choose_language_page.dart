import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/session/language_names.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/brand_theme.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/account_cubit.dart';

/// Picks one language, then goes on to its goal. A language the user already
/// studies opens its center.
class ChooseLanguagePage extends StatefulWidget {
  const ChooseLanguagePage({super.key, this.initial});

  /// Language selected from the start.
  final String? initial;

  @override
  State<ChooseLanguagePage> createState() => _ChooseLanguagePageState();
}

class _ChooseLanguagePageState extends State<ChooseLanguagePage> {
  late String? _chosen = learningLanguages.contains(widget.initial)
      ? widget.initial
      : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AccountCubit>().state;
    return Scaffold(
      body: SafeArea(
        child: PageBody(
          maxWidth: 560,
          children: [
            const SizedBox(height: 12),
            Text(
              l10n.chooseLanguageTitle,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            for (final code in learningLanguages)
              BrandTheme(
                languageCode: code,
                child: _LanguageCard(
                  code: code,
                  selected: _chosen == code,
                  studying: state.studies(code),
                  onTap: () => setState(() => _chosen = code),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              l10n.chooseLanguageLater,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: switch (_chosen) {
                null => null,
                final code when state.studies(code) => () => context.go(
                  RouteNames.center(code),
                ),
                final code => () => context.push(RouteNames.goal(code)),
              },
              child: Text(l10n.chooseLanguageContinue),
            ),
            if (state.enrollments.isNotEmpty)
              TextButton(
                onPressed: () => context.go(RouteNames.overview),
                child: Text(l10n.chooseLanguageSkip),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.code,
    required this.selected,
    required this.studying,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final bool studying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected ? scheme.onPrimaryContainer : scheme.outlineVariant,
            width: selected ? 3 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 112,
                  constraints: const BoxConstraints(minHeight: 104),
                  color: theme.heroColor,
                  alignment: Alignment.bottomCenter,
                  child: MascotHalo(languageCode: code, size: 92),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.languageName(code),
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          l10n.languagePitch(code),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (studying)
                          Text(
                            l10n.studyingTag,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (selected)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Icon(
                      AppIcons.checkCircle,
                      color: scheme.onPrimaryContainer,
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
