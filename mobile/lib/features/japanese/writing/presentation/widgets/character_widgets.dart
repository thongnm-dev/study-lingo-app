import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/router/route_names.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../learning/domain/entities/library.dart';
import '../../../../learning/presentation/widgets/listen_button.dart';
import '../../../../learning/presentation/widgets/review_words.dart';
import '../../domain/entities/character.dart';
import '../../domain/entities/japanese_script.dart';
import 'stroke_order_view.dart';

String characterPath(JapaneseScript script, String symbol) =>
    RouteNames.centerSection(
      'ja',
      '${script.name}/${Uri.encodeComponent(symbol)}',
    );

String practicePath(
  JapaneseScript script,
  Iterable<String> symbols,
) => RouteNames.centerSection(
  'ja',
  '${script.name}/practice?chars=${Uri.encodeQueryComponent(symbols.join())}',
);

/// Starts writing [symbols], on top of the current page.
class PracticeButton extends StatelessWidget {
  const PracticeButton({
    super.key,
    required this.script,
    required this.symbols,
    this.label,
    this.outlined = false,
  });

  final JapaneseScript script;
  final Iterable<String> symbols;
  final String? label;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    void open() => context.push(practicePath(script, symbols));
    const icon = Icon(AppIcons.writing, size: 20);
    final text = Text(
      label ?? AppLocalizations.of(context).writingTitle,
      textAlign: TextAlign.center,
    );
    return outlined
        ? OutlinedButton.icon(onPressed: open, icon: icon, label: text)
        : FilledButton.icon(onPressed: open, icon: icon, label: text);
  }
}

/// A character with a line below it. The bar at the bottom grows as it is
/// remembered longer.
class CharacterTile extends StatelessWidget {
  const CharacterTile({
    super.key,
    required this.symbol,
    this.about = '',
    this.twin,
    this.review,
    this.tracked = true,
    this.selected = false,
    this.width,
    this.onTap,
  });

  final String symbol;
  final String about;

  /// The same sound in the other script.
  final String? twin;
  final ReviewState? review;

  /// Whether to tell how well it is remembered.
  final bool tracked;
  final bool selected;

  /// Fills the parent when null.
  final double? width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: tracked ? AppLocalizations.of(context).reviewState(review) : null,
      selected: selected,
      button: onTap != null,
      child: SizedBox(
        width: width,
        child: Material(
          color: scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected
                  ? scheme.onPrimaryContainer
                  : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 4, 2, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (text, size) in [
                          (symbol, 26.0),
                          if (twin case final twin?) (twin, 16.0),
                        ])
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ScriptText(text, size: size),
                          ),
                        if (about.isNotEmpty)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              about,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (review case final review?)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (review.strength + 1) / 5,
                        child: Container(height: 5, color: scheme.primary),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How well reading and writing are remembered.
class CharacterReviews extends StatelessWidget {
  const CharacterReviews(this.character, {super.key});

  final JapaneseCharacter character;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final JapaneseCharacter(:read, :write) = character;
    if (read == null && write == null) return Text(l10n.jaNotLearned);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.jaReadState(l10n.reviewState(read))),
        if (write != null) Text(l10n.jaWriteState(l10n.reviewState(write))),
      ],
    );
  }
}

class PartTitle extends StatelessWidget {
  const PartTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Example words of the level. Nothing while there are none.
class CharacterWords extends StatelessWidget {
  const CharacterWords({super.key, required this.title, required this.words});

  final String title;
  final List<ExampleWord> words;

  @override
  Widget build(BuildContext context) => words.isEmpty
      ? const SizedBox.shrink()
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PartTitle(title),
            for (final w in words)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  w.kana == w.written ? w.written : '${w.written}  ${w.kana}',
                  locale: const Locale('ja'),
                ),
                subtitle: Text(w.meaning),
                trailing: w.audio.isEmpty
                    ? const Icon(AppIcons.chevronRight, size: 18)
                    : ListenButton(src: w.audio),
                onTap: () => context.go(
                  RouteNames.centerSection('ja', 'vocabulary/${w.id}'),
                ),
              ),
          ],
        );
}

/// The drawing beside the facts on a tablet, above them on a phone.
class CharacterLayout extends StatelessWidget {
  const CharacterLayout({
    super.key,
    required this.symbol,
    required this.script,
    required this.back,
    required this.children,
  });

  final String symbol;
  final JapaneseScript script;
  final String back;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final glyph = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(child: CharacterGlyph(symbol)),
      ),
    );
    final facts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () =>
                context.go(RouteNames.centerSection('ja', script.name)),
            icon: const Icon(AppIcons.chevronLeft, size: 18),
            label: Text(back),
          ),
          const SizedBox(height: 8),
          if (constraints.maxWidth >= 640)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: glyph),
                const SizedBox(width: 24),
                Expanded(child: facts),
              ],
            )
          else ...[
            glyph,
            const SizedBox(height: 16),
            facts,
          ],
          const SizedBox(height: 24),
          Text(
            l10n.jaStrokeSource,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
