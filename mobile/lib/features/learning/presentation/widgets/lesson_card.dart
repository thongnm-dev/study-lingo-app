import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/lesson.dart';
import 'listen_button.dart';
import 'study_text.dart';

/// One thing to learn. [id] is the step it stands for.
class LessonCard {
  const LessonCard({required this.id, required this.builder});

  final String id;
  final WidgetBuilder builder;
}

/// The frame of a card: what kind it is, the word or pattern, and the rest.
class CardBody extends StatelessWidget {
  const CardBody({
    super.key,
    required this.kind,
    required this.title,
    this.audio = '',
    this.glyph = false,
    required this.children,
  });

  final String kind;
  final String title;
  final String audio;

  /// Shows [title] as one large character.
  final bool glyph;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StepName(kind),
        const SizedBox(height: 8),
        Row(
          children: [
            Flexible(
              child: StudyText(
                title,
                style: glyph
                    ? theme.textTheme.headlineLarge?.copyWith(
                        fontSize: 88,
                        height: 1.2,
                      )
                    : theme.textTheme.headlineLarge,
              ),
            ),
            const SizedBox(width: 8),
            ListenButton(src: audio, auto: true),
          ],
        ),
        for (final child in children) ...[const SizedBox(height: 12), child],
      ],
    );
  }
}

class StepName extends StatelessWidget {
  const StepName(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      name,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
  }
}

/// The meaning of a word, in large text.
class Meaning extends StatelessWidget {
  const Meaning(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      StudyText(text, style: Theme.of(context).textTheme.titleMedium);
}

/// A running explanation.
class Explanation extends StatelessWidget {
  const Explanation(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      StudyText(text, style: Theme.of(context).textTheme.bodyLarge);
}

/// Short facts side by side, such as reading and word class. Empty ones are
/// left out.
class Facts extends StatelessWidget {
  const Facts(this.facts, {super.key});

  final List<(String name, String value)> facts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (name, value) in facts)
          if (value.isNotEmpty)
            MergeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    StudyText(
                      value,
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

/// The parts of a pattern, in order.
class Formula extends StatelessWidget {
  const Formula(this.parts, {super.key});

  final List<String> parts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final part in parts)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: StudyText(
              part,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
      ],
    );
  }
}

/// A sentence with its reading, meaning and recording.
class SentenceBody extends StatelessWidget {
  const SentenceBody({
    super.key,
    required this.text,
    this.reading = '',
    this.meaning = '',
  });

  final String text;
  final String reading;
  final String meaning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudyText(text, style: theme.textTheme.titleMedium),
        if (reading.isNotEmpty) Text(reading),
        if (meaning.isNotEmpty)
          Text(
            meaning,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
      ],
    );
  }
}

class Examples extends StatelessWidget {
  const Examples(this.examples, {super.key});

  final List<Example> examples;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final e in examples)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: SentenceBody(
                    text: e.text,
                    reading: e.pinyin,
                    meaning: e.meaning,
                  ),
                ),
                ListenButton(src: e.audio),
              ],
            ),
          ),
        ),
    ],
  );
}

class Mistakes extends StatelessWidget {
  const Mistakes(this.mistakes, {super.key});

  final List<Mistake> mistakes;

  @override
  Widget build(BuildContext context) {
    if (mistakes.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.studyMistakes, style: theme.textTheme.titleLarge),
        for (final m in mistakes)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: l10n.studyWrong,
                  child: StudyText(
                    m.wrong,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
                Semantics(
                  label: l10n.studyRight,
                  child: StudyText(
                    m.right,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: context.palette.success,
                    ),
                  ),
                ),
                StudyText(
                  m.why,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
