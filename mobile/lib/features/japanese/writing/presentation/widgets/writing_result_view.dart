import 'package:flutter/material.dart';

import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/stroke/geometry.dart';
import '../../../../../core/stroke/writing_result.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../domain/services/writing_feedback.dart';
import 'character_painter.dart';

/// The learner's character beside the model, the four criteria and one piece
/// of advice.
class WritingResultView extends StatefulWidget {
  const WritingResultView({
    super.key,
    required this.symbol,
    required this.written,
    required this.model,
    required this.result,
  });

  final String symbol;
  final List<List<Offset>> written;
  final List<Stroke> model;
  final WritingResult result;

  @override
  State<WritingResultView> createState() => _WritingResultViewState();
}

class _WritingResultViewState extends State<WritingResultView> {
  late final _model = strokeOffsets(widget.model);
  bool _overlay = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final feedback = CharacterFeedback(
      l10n,
      widget.result,
      written: widget.written.length,
      model: _model.length,
    );
    final stroke = feedback.stroke;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnswerVerdict(
          right: widget.result.accepted,
          text: widget.result.accepted ? l10n.writingAccepted : l10n.jaNotYet,
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final (label, caption, painter) in [
                (
                  l10n.jaYours(widget.symbol),
                  l10n.jaYourCharacter,
                  CharacterPainter(
                    scheme: scheme,
                    ghost: _overlay ? _model : const [],
                    ink: widget.written,
                  ),
                ),
                (
                  l10n.jaModelOf(widget.symbol),
                  stroke == null
                      ? l10n.jaModel
                      : l10n.jaModelStroke(stroke + 1),
                  CharacterPainter(scheme: scheme, ink: _model, focus: stroke),
                ),
              ])
                Expanded(
                  child: Column(
                    children: [
                      CharacterBox(label: label, painter: painter),
                      const SizedBox(height: 4),
                      Text(
                        caption,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FilterChip(
          label: Text(l10n.jaOverlay),
          selected: _overlay,
          onSelected: (on) => setState(() => _overlay = on),
        ),
        for (final (:name, :text, :ok) in feedback.criteria)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      name,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  Icon(
                    ok ? AppIcons.check : AppIcons.close,
                    size: 18,
                    color: ok ? context.palette.success : scheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 5,
                    child: Text(
                      text,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: ok ? null : scheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (feedback.advice case final advice?) ...[
          const SizedBox(height: 8),
          Text(advice, style: theme.textTheme.bodyLarge),
        ],
      ],
    );
  }
}

/// Right or not, as color, icon and words.
class AnswerVerdict extends StatelessWidget {
  const AnswerVerdict({super.key, required this.right, required this.text});

  final bool right;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = right ? context.palette.success : theme.colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(right ? AppIcons.check : AppIcons.close, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
