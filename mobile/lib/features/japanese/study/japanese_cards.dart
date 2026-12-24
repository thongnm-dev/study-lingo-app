import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import '../writing/presentation/widgets/stroke_order_view.dart';
import 'japanese_study.dart';

class JapaneseKanaCard extends StatelessWidget {
  const JapaneseKanaCard(this.k, {super.key});

  final JapaneseKana k;

  @override
  Widget build(BuildContext context) {
    return CardBody(
      kind: k.script,
      title: '${k.symbol}  ${k.romaji}',
      audio: k.audio,
      children: [
        Center(child: CharacterGlyph(k.symbol)),
        if (k.mnemonic.isNotEmpty) Explanation(k.mnemonic),
      ],
    );
  }
}

class JapaneseKanjiCard extends StatelessWidget {
  const JapaneseKanjiCard(this.k, {super.key});

  final JapaneseKanji k;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardBody(
      kind: 'Kanji',
      title: '${k.symbol}  ${k.hanViet}',
      children: [
        Meaning(k.meaning),
        Center(child: CharacterGlyph(k.symbol)),
        Facts([
          (l10n.jaOn, k.on.join('、')),
          (l10n.jaKun, k.kun.join('、')),
          (l10n.studyRadical, k.radical),
          (l10n.studyStrokes, '${k.strokes}'),
        ]),
      ],
    );
  }
}

class JapaneseWordCard extends StatelessWidget {
  const JapaneseWordCard(this.v, {super.key});

  final JapaneseWord v;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardBody(
      kind: l10n.sectionVocabulary,
      title: v.written,
      audio: v.audio,
      children: [
        Facts([
          (l10n.jaReading, v.kana == v.written ? '' : v.kana),
          (l10n.studyHanViet, v.hanViet),
          (l10n.studyWordClass, v.kind),
          (l10n.jaPitch, '${v.pitch ?? ''}'),
        ]),
        Meaning(v.meaning),
        Examples(v.examples),
      ],
    );
  }
}

class JapanesePointCard extends StatelessWidget {
  const JapanesePointCard(this.g, {super.key});

  final JapanesePoint g;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardBody(
      kind: l10n.studyPattern,
      title: g.pattern,
      children: [
        Meaning(g.meaning),
        Formula(g.connection),
        Facts([
          (
            l10n.jaPoliteness,
            switch (g.politeness) {
              'plain' => l10n.jaPlain,
              'polite' => l10n.jaPolite,
              'honorific' => l10n.jaHonorific,
              _ => l10n.jaHumble,
            },
          ),
        ]),
        Explanation(g.explanation),
        Examples(g.examples),
        Mistakes(g.mistakes),
      ],
    );
  }
}
