import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_icons.dart';
import '../stroke/writing_result.dart';
import '../theme/app_palette.dart';

/// Verdict on a handwritten character with at most two things to fix, so the
/// learner is not faced with a long list.
class WritingFeedback extends StatelessWidget {
  const WritingFeedback({super.key, required this.result});

  final WritingResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final color = result.accepted
        ? context.palette.success
        : theme.colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                result.accepted ? AppIcons.check : AppIcons.edit,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  result.accepted ? l10n.writingAccepted : l10n.writingTryAgain,
                  style: theme.textTheme.titleMedium?.copyWith(color: color),
                ),
              ),
            ],
          ),
          for (final issue in result.issues.take(2))
            Text(
              _describe(l10n, issue),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }

  /// Stroke numbers count from 1. They follow the learner's own order except
  /// for missing strokes, which only exist in the model character.
  String _describe(AppLocalizations l10n, WritingIssue issue) {
    String numbers(List<int> strokes) =>
        strokes.map((i) => '${i + 1}').join(', ');
    final written = numbers(issue.written);
    final template = numbers(issue.template);
    return switch (issue.kind) {
      WritingIssueKind.missing => l10n.writingIssueMissing(template),
      WritingIssueKind.extra => l10n.writingIssueExtra(written),
      WritingIssueKind.wrongOrder => l10n.writingIssueOrder(written, template),
      WritingIssueKind.reversed => l10n.writingIssueReversed(written),
      WritingIssueKind.shape => l10n.writingIssueShape(written),
      WritingIssueKind.lookalike => l10n.writingIssueLookalike(issue.char!),
      WritingIssueKind.offset => l10n.writingIssueOffset(written),
    };
  }
}
