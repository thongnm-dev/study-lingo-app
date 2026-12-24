import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import 'english_study.dart';

/// English needs no marking beside Vietnamese.
List<InlineSpan> englishSpans(BuildContext _, String text) => [
  TextSpan(text: text),
];

class EnglishWordCard extends StatelessWidget {
  const EnglishWordCard(this.v, {super.key});

  final EnglishWord v;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardBody(
      kind: l10n.sectionVocabulary,
      title: v.word,
      audio: v.audio,
      children: [
        Facts([
          (l10n.enIpaUs, v.ipaUs),
          (l10n.enIpaUk, v.ipaUk == v.ipaUs ? '' : v.ipaUk),
          (l10n.studyWordClass, v.kind),
        ]),
        Meaning(v.meaning),
        Examples(v.examples),
      ],
    );
  }
}

class EnglishPointCard extends StatelessWidget {
  const EnglishPointCard(this.g, {super.key});

  final EnglishPoint g;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardBody(
      kind: l10n.sectionGrammar,
      title: g.title,
      children: [
        Explanation(g.usage),
        Formula(g.formula),
        Explanation(g.explanation),
        Examples(g.examples),
        Mistakes(g.mistakes),
      ],
    );
  }
}
