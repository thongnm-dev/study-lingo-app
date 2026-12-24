import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../learning/domain/entities/library.dart';
import '../../learning/domain/entities/unit.dart';
import '../../learning/presentation/pages/practice_page.dart';
import '../../learning/presentation/pages/review_page.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import '../../learning/presentation/widgets/library_view.dart';
import '../../learning/presentation/widgets/listen_button.dart';
import '../../learning/presentation/widgets/study_text.dart';
import 'chinese_cards.dart';
import 'chinese_study.dart';
import 'dialogue_view.dart';

/// Everything is grouped by the text it comes from.
LessonLink _link(Json json) {
  final step = ChineseStep.fromJson(json);
  final textId = json['textUnitId'] as String;
  final text = json['textUnitTitleVi'] as String;
  return LessonLink(
    unit: step,
    title: '$text ${step.title}',
    path: step.pathIn(textId),
    group: (id: textId, title: text),
  );
}

class ChineseVocabularyList extends StatelessWidget {
  const ChineseVocabularyList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StudyScript(
      spans: chineseSpans,
      child: LibraryView<ChineseWord>(
        lang: 'zh',
        kind: LibraryKind.vocabulary,
        parse: chineseWord,
        link: _link,
        row: (v) => (text: v.word, reading: v.pinyin, meaning: v.meaning),
        reading: l10n.zhPinyin,
        searchHelp: l10n.zhSearchHelp,
      ),
    );
  }
}

class ChineseGrammarList extends StatelessWidget {
  const ChineseGrammarList({super.key});

  @override
  Widget build(BuildContext context) => StudyScript(
    spans: chineseSpans,
    child: LibraryView<ChinesePoint>(
      lang: 'zh',
      kind: LibraryKind.grammar,
      parse: chinesePoint,
      link: _link,
      row: (g) => (text: g.pattern, reading: '', meaning: g.explanation),
      searchHelp: AppLocalizations.of(context).zhSearchHelp,
    ),
  );
}

typedef _WordDetail = ({
  LibraryEntry<ChineseWord> entry,
  List<ChineseHanzi> characters,
  List<ChineseWord> related,
});

class ChineseWordView extends StatelessWidget {
  const ChineseWordView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => StudyScript(
    spans: chineseSpans,
    child: EntryView<_WordDetail>(
      lang: 'zh',
      kind: LibraryKind.vocabulary,
      id: id,
      parse: (json) => (
        entry: LibraryEntry.fromJson(json, chineseWord, _link),
        characters: listOf(json['characters'], chineseHanzi),
        related: listOf(json['related'], chineseWord),
      ),
      entry: (d) => d.entry,
      card: (d) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChineseWordCard(d.entry.item),
          WordCharacters(
            title: AppLocalizations.of(context).zhHanziInWord,
            characters: [
              for (final h in d.characters)
                (
                  symbol: h.symbol,
                  about: '${h.pinyin}, ${h.hanViet}: ${h.meaning}',
                  path: null,
                ),
            ],
          ),
          RelatedWords(
            lang: 'zh',
            words: [
              for (final v in d.related)
                (id: v.id, text: v.word, meaning: v.meaning),
            ],
          ),
        ],
      ),
    ),
  );
}

class ChinesePointView extends StatelessWidget {
  const ChinesePointView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => StudyScript(
    spans: chineseSpans,
    child: EntryView<LibraryEntry<ChinesePoint>>(
      lang: 'zh',
      kind: LibraryKind.grammar,
      id: id,
      parse: (json) => LibraryEntry.fromJson(json, chinesePoint, _link),
      entry: (e) => e,
      card: (e) => ChinesePointCard(e.item),
    ),
  );
}

class ChinesePracticePage extends StatelessWidget {
  const ChinesePracticePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) =>
      PointPracticePage(lang: 'zh', id: id, spans: chineseSpans);
}

/// Asks by ear when there is a recording, because tones are heard first.
class ChineseReviewPage extends StatelessWidget {
  const ChineseReviewPage({super.key});

  @override
  Widget build(BuildContext context) => ReviewPage<ChineseWord, ChinesePoint>(
    lang: 'zh',
    word: chineseWord,
    point: chinesePoint,
    spans: chineseSpans,
    faces: (l10n, card) {
      if (card.word case final v?) {
        final pinyin = (
          label: l10n.zhReviewHintPinyin,
          view: Meaning(v.pinyin),
        );
        final word = ReviewPrompt(v.word);
        final heard = v.audio.isNotEmpty;
        return (
          front: heard
              ? ListenButton(src: v.audio, auto: true, label: l10n.studyListen)
              : word,
          ask: heard ? l10n.zhReviewAskSound : l10n.reviewAskReading,
          hints: [
            pinyin,
            if (heard) (label: l10n.zhReviewHintHanzi, view: word),
          ],
          back: ChineseWordCard(v),
        );
      }
      final g = card.point!;
      return (
        front: ReviewPrompt(g.pattern),
        ask: l10n.zhReviewAskPoint,
        hints: const [],
        back: ChinesePointCard(g),
      );
    },
  );
}
