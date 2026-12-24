import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../l10n/app_localizations.dart';

class PlayerCloseButton extends StatelessWidget {
  const PlayerCloseButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).studyLeave,
    icon: const Icon(AppIcons.close),
    onPressed: onPressed,
  );
}

/// Way out and progress, on top of every full-screen exercise.
class PlayerHead extends StatelessWidget {
  const PlayerHead({
    super.key,
    required this.index,
    required this.total,
    required this.onLeave,
  });

  final int index;
  final int total;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
    child: Row(
      children: [
        PlayerCloseButton(onPressed: onLeave),
        const SizedBox(width: 8),
        Expanded(
          child: LinearProgressIndicator(
            value: index / total,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            semanticsLabel: AppLocalizations.of(context).studyProgress,
          ),
        ),
        const SizedBox(width: 12),
        ExcludeSemantics(child: Text('${min(index + 1, total)}/$total')),
      ],
    ),
  );
}

/// The mascot with a title and a few lines under it.
class PlayerCover extends StatelessWidget {
  const PlayerCover({
    super.key,
    required this.lang,
    required this.title,
    required this.children,
  });

  final String lang;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        ClipOval(
          child: ColoredBox(
            color: theme.heroColor,
            child: MascotHalo(languageCode: lang, size: 160),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        for (final child in children) ...[const SizedBox(height: 12), child],
      ],
    );
  }
}

/// The result in figures, under the title of a [PlayerCover].
class PlayerScore extends StatelessWidget {
  const PlayerScore(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleLarge?.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
  }
}
