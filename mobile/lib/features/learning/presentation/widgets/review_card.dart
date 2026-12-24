import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/library.dart';
import 'review_words.dart';
import 'study_view.dart';

/// What to review today. On the home page [onlyDue] keeps it away while there
/// is nothing, so it doesn't push the next lesson down.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.lang, this.onlyDue = false});

  final String lang;
  final bool onlyDue;

  @override
  Widget build(BuildContext context) => StudyView<ReviewSummary>(
    lang: lang,
    path: '/reviews/summary',
    parse: ReviewSummary.fromJson,
    placeholder: (_) => const SizedBox.shrink(),
    builder: (context, summary) {
      if (onlyDue && summary.due == 0) return const SizedBox.shrink();
      final theme = Theme.of(context);
      final l10n = AppLocalizations.of(context);
      final due = summary.due > 0;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              spacing: 12,
              overflowSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      due ? l10n.reviewDueTitle : l10n.reviewTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      due
                          ? [
                              if (summary.words > 0)
                                l10n.reviewWords(summary.words),
                              if (summary.points > 0)
                                l10n.reviewPatterns(summary.points),
                            ].join(', ')
                          : switch (summary.nextAt) {
                              final at? =>
                                '${l10n.reviewAllDone} '
                                    '${l10n.reviewNext(l10n.when(at))}',
                              null => l10n.reviewIntro,
                            },
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (due)
                  FilledButton(
                    onPressed: () =>
                        context.push(RouteNames.centerSection(lang, 'review')),
                    child: Text(l10n.reviewNow),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
