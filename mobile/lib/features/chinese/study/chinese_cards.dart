import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import 'chinese_study.dart';

class ChineseWordCard extends StatelessWidget {
  const ChineseWordCard(this.v, {super.key});

  final ChineseWord v;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardBody(
      kind: l10n.sectionVocabulary,
      title: v.word,
      audio: v.audio,
      children: [
        Facts([
          (l10n.zhPinyin, v.pinyin),
          (l10n.studyHanViet, v.hanViet),
          (l10n.studyWordClass, v.kind),
        ]),
        Meaning(v.meaning),
        Examples(v.examples),
      ],
    );
  }
}

class ChinesePointCard extends StatelessWidget {
  const ChinesePointCard(this.g, {super.key});

  final ChinesePoint g;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardBody(
      kind: l10n.studyPattern,
      title: g.pattern,
      children: [
        Formula(g.wordOrder),
        if (g.contrast.isNotEmpty) Explanation(g.contrast),
        Explanation(g.explanation),
        Examples(g.examples),
        Mistakes(g.mistakes),
      ],
    );
  }
}

class ChineseHanziCard extends StatelessWidget {
  const ChineseHanziCard(this.h, {super.key});

  final ChineseHanzi h;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardBody(
      kind: h.writable ? l10n.zhHanziWrite : l10n.zhHanziRead,
      title: h.symbol,
      glyph: true,
      children: [
        Meaning(h.meaning),
        Facts([
          (l10n.zhPinyin, h.pinyin),
          (l10n.studyHanViet, h.hanViet),
          (l10n.studyRadical, h.radical),
          (l10n.studyStrokes, '${h.strokes}'),
        ]),
        if (h.mnemonic.isNotEmpty) Explanation(h.mnemonic),
      ],
    );
  }
}
