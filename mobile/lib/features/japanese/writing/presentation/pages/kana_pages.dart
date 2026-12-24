import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/di/service_locator.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../../core/widgets/brand_theme.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../learning/presentation/widgets/listen_button.dart';
import '../../../../learning/presentation/widgets/player_frame.dart';
import '../../../../learning/presentation/widgets/study_view.dart';
import '../../../../learning/presentation/widgets/unit_widgets.dart';
import '../../domain/entities/character.dart';
import '../../domain/entities/japanese_script.dart';
import '../bloc/strokes_cubit.dart';
import '../widgets/character_widgets.dart';
import '../widgets/stroke_order_view.dart';

/// The chart of Hiragana or Katakana. A character opens a quick look.
class KanaChart extends StatelessWidget {
  const KanaChart({super.key, required this.script});

  final JapaneseScript script;

  @override
  Widget build(BuildContext context) => StudyView<List<KanaEntry>>(
    lang: 'ja',
    path: '/kana',
    parse: KanaEntry.list,
    builder: (_, all) => _Chart(script: script, all: all),
  );
}

class _Chart extends StatefulWidget {
  const _Chart({required this.script, required this.all});

  final JapaneseScript script;
  final List<KanaEntry> all;

  @override
  State<_Chart> createState() => _ChartState();
}

class _ChartState extends State<_Chart> {
  KanaGroup _group = KanaGroup.basic;
  bool _pairs = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final katakana = widget.script == JapaneseScript.katakana;
    final mine = widget.all.where((k) => k.script == widget.script).toList();
    final basic = mine.where((k) => k.group == KanaGroup.basic);
    final shown = mine.where((k) => k.group == _group);
    final fresh = learnedCount(mine) == 0 && _group == KanaGroup.basic;
    final next = nextRow(shown);
    final columns = _group == KanaGroup.combo
        ? const ['a', 'u', 'o']
        : const ['a', 'i', 'u', 'e', 'o'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.jaLearnedBasic(learnedCount(basic), basic.length),
          style: muted,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final group in KanaGroup.values)
              if (group != KanaGroup.loanword || katakana)
                ChoiceChip(
                  label: Text(switch (group) {
                    KanaGroup.basic => l10n.jaGroupBasic,
                    KanaGroup.voiced => l10n.jaGroupVoiced,
                    KanaGroup.combo => l10n.jaGroupCombo,
                    KanaGroup.loanword => l10n.jaGroupLoanword,
                  }),
                  selected: _group == group,
                  onSelected: (_) => setState(() => _group = group),
                ),
            if (katakana && _group != KanaGroup.loanword)
              FilterChip(
                label: Text(l10n.jaPairs),
                selected: _pairs,
                onSelected: (on) => setState(() => _pairs = on),
              ),
          ],
        ),
        if (_group == KanaGroup.loanword)
          Text(l10n.jaLoanwordNote, style: muted),
        if (_group == KanaGroup.combo) Text(l10n.jaComboNote, style: muted),
        const SizedBox(height: 8),
        for (final (i, row) in kanaRows(shown).indexed) ...[
          if (fresh && i == 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                l10n.jaStartHere(row.map((k) => k.romaji).join(', ')),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  for (final column in columns)
                    Expanded(
                      child: switch (row
                          .where((k) => k.column == column)
                          .firstOrNull) {
                        final k? => CharacterTile(
                          symbol: k.symbol,
                          about: k.romaji,
                          twin: _pairs
                              ? sameSound(k, widget.all)?.symbol
                              : null,
                          review: k.read,
                          selected: fresh && i == 0,
                          onTap: () => _look(k),
                        ),
                        null => const SizedBox.shrink(),
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (next.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: PracticeButton(
              script: widget.script,
              symbols: next.map((k) => k.symbol),
              label: l10n.jaPracticeRow(next.first.romaji),
            ),
          ),
      ],
    );
  }

  Future<void> _look(KanaEntry k) => AppBottomSheet.show<void>(
    context: context,
    builder: (sheet) => BrandTheme(
      languageCode: 'ja',
      child: Builder(
        builder: (_) {
          final l10n = AppLocalizations.of(sheet);
          void open(void Function() go) {
            Navigator.of(sheet).pop();
            go();
          }

          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    k.romaji,
                    style: Theme.of(sheet).textTheme.headlineSmall,
                  ),
                  ListenButton(src: k.audio, auto: true),
                ],
              ),
              const SizedBox(height: 8),
              CharacterGlyph(k.symbol, compact: true),
              const SizedBox(height: 16),
              TwoButtons(
                other: OutlinedButton(
                  onPressed: () =>
                      open(() => context.go(characterPath(k.script, k.symbol))),
                  child: Text(l10n.jaDetail),
                ),
                main: FilledButton(
                  onPressed: () => open(
                    () => context.push(
                      practicePath(k.script, writtenParts(k.symbol)),
                    ),
                  ),
                  child: Text(l10n.writingTitle),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// One character of Hiragana or Katakana.
class KanaDetail extends StatelessWidget {
  const KanaDetail({super.key, required this.script, required this.symbol});

  final JapaneseScript script;
  final String symbol;

  @override
  Widget build(BuildContext context) => StudyView<List<KanaEntry>>(
    lang: 'ja',
    path: '/kana',
    parse: KanaEntry.list,
    builder: (_, all) {
      final mine = all.where((k) => k.script == script).toList();
      final at = mine.indexWhere((k) => k.symbol == symbol);
      if (at < 0) return const StudyEmpty(lang: 'ja', gone: true);
      return _KanaBody(
        key: ValueKey(symbol),
        k: mine[at],
        all: all,
        before: at == 0 ? null : mine[at - 1],
        after: mine.elementAtOrNull(at + 1),
      );
    },
  );
}

class _KanaBody extends StatelessWidget {
  const _KanaBody({
    super.key,
    required this.k,
    required this.all,
    required this.before,
    required this.after,
  });

  final KanaEntry k;
  final List<KanaEntry> all;
  final KanaEntry? before;
  final KanaEntry? after;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parts = writtenParts(k.symbol);
    void open(KanaEntry other) =>
        context.go(characterPath(other.script, other.symbol));
    Widget tiles(Iterable<KanaEntry> list) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in list)
          CharacterTile(
            symbol: o.symbol,
            about: o.romaji,
            tracked: false,
            selected: o == k,
            width: 64,
            onTap: o == k ? null : () => open(o),
          ),
      ],
    );
    return CharacterLayout(
      symbol: k.symbol,
      script: k.script,
      back: l10n.jaBackToChart(k.script.label),
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                '${k.script.label}: ${k.romaji}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            ListenButton(src: k.audio, auto: true),
          ],
        ),
        if (_note(l10n) case final note?) ...[
          const SizedBox(height: 8),
          Text(note),
        ],
        const SizedBox(height: 8),
        CharacterReviews(k),
        if (k.mnemonic.isNotEmpty) ...[
          PartTitle(l10n.jaMnemonic),
          Text(k.mnemonic),
        ],
        if (parts.length > 1) ...[
          PartTitle(l10n.jaMadeOf),
          tiles([
            for (final part in parts) ...all.where((o) => o.symbol == part),
          ]),
        ],
        BlocProvider(
          create: (_) => StrokesCubit(getIt())..load([k.symbol]),
          child: BlocBuilder<StrokesCubit, StrokesState>(
            builder: (_, state) {
              final rivals = state.strokes?[k.symbol]?.rivals.keys ?? const [];
              if (rivals.isEmpty) return const SizedBox.shrink();
              final list = [
                k,
                for (final r in rivals) ...all.where((o) => o.symbol == r),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PartTitle(l10n.jaRivals),
                  tiles(list),
                  const SizedBox(height: 8),
                  PracticeButton(
                    script: k.script,
                    symbols: list.map((o) => o.symbol),
                    label: l10n.jaPracticeRivals,
                    outlined: true,
                  ),
                ],
              );
            },
          ),
        ),
        CharacterWords(
          title: k.script == JapaneseScript.katakana
              ? l10n.jaLoanwords
              : l10n.jaExampleWords,
          words: k.words,
        ),
        if (sameSound(k, all) case final twin?) ...[
          PartTitle(l10n.jaSameSound(twin.script.label)),
          tiles([twin]),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: PracticeButton(script: k.script, symbols: parts),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (before case final o?)
              TextButton.icon(
                onPressed: () => open(o),
                icon: const Icon(AppIcons.chevronLeft, size: 18),
                label: Text(o.symbol, locale: const Locale('ja')),
              )
            else
              const SizedBox.shrink(),
            if (after case final o?)
              TextButton.icon(
                onPressed: () => open(o),
                icon: const Icon(AppIcons.chevronRight, size: 18),
                iconAlignment: IconAlignment.end,
                label: Text(o.symbol, locale: const Locale('ja')),
              ),
          ],
        ),
      ],
    );
  }

  /// For characters that are not read as their romaji says.
  String? _note(AppLocalizations l10n) => switch (k.symbol) {
    'を' || 'ヲ' => l10n.jaNoteWo,
    'は' => l10n.jaNoteHa,
    'へ' => l10n.jaNoteHe,
    'ぢ' || 'ヂ' => l10n.jaNoteDi,
    'づ' || 'ヅ' => l10n.jaNoteDu,
    _ => null,
  };
}
