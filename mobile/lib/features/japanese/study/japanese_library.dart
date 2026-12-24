import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../learning/domain/entities/library.dart';
import '../../learning/domain/entities/unit.dart';
import '../../learning/presentation/pages/practice_page.dart';
import '../../learning/presentation/pages/review_page.dart';
import '../../learning/presentation/widgets/library_view.dart';
import '../../learning/presentation/widgets/study_text.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import 'furigana.dart';
import 'japanese_cards.dart';
import 'japanese_study.dart';
import '../writing/domain/entities/japanese_script.dart';
import '../writing/presentation/widgets/character_widgets.dart';

LessonLink _link(Json json) {
  final unit = JapaneseUnit.fromJson(json);
  final stage = json['stageTitleVi'] as String;
  return LessonLink(
    unit: unit,
    title: unit.title,
    path: unit.path,
    group: (id: stage, title: stage),
  );
}

/// Words are grouped by lesson, patterns by stage.
LessonLink _wordLink(Json json) {
  final LessonLink(:unit, :title, :path) = _link(json);
  return LessonLink(
    unit: unit,
    title: title,
    path: path,
    group: (id: unit.id, title: title),
  );
}

String _reading(JapaneseWord v) => v.kana == v.written ? '' : v.kana;

class JapaneseVocabularyList extends StatelessWidget {
  const JapaneseVocabularyList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StudyScript(
      spans: furiganaSpans(readings: false),
      child: LibraryView<JapaneseWord>(
        lang: 'ja',
        kind: LibraryKind.vocabulary,
        parse: japaneseWord,
        link: _wordLink,
        row: (v) => (text: v.written, reading: _reading(v), meaning: v.meaning),
        reading: l10n.jaReading,
        searchHelp: l10n.jaSearchHelp,
      ),
    );
  }
}

class JapaneseGrammarList extends StatelessWidget {
  const JapaneseGrammarList({super.key});

  @override
  Widget build(BuildContext context) => StudyScript(
    spans: furiganaSpans(readings: false),
    child: LibraryView<JapanesePoint>(
      lang: 'ja',
      kind: LibraryKind.grammar,
      parse: japanesePoint,
      link: _link,
      row: (g) => (text: g.pattern, reading: '', meaning: g.meaning),
      searchHelp: AppLocalizations.of(context).jaSearchHelp,
    ),
  );
}

typedef _WordDetail = ({
  LibraryEntry<JapaneseWord> entry,
  List<JapaneseKanji> characters,
  List<JapaneseWord> related,
});

class JapaneseWordView extends StatelessWidget {
  const JapaneseWordView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Furigana(
    builder: (spans, toggle) => StudyScript(
      spans: spans,
      child: EntryView<_WordDetail>(
        lang: 'ja',
        kind: LibraryKind.vocabulary,
        id: id,
        parse: (json) => (
          entry: LibraryEntry.fromJson(json, japaneseWord, _wordLink),
          characters: listOf(json['characters'], japaneseKanji),
          related: listOf(json['related'], japaneseWord),
        ),
        entry: (d) => d.entry,
        tools: toggle,
        card: (d) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            JapaneseWordCard(d.entry.item),
            WordCharacters(
              title: AppLocalizations.of(context).jaKanjiInWord,
              characters: [
                for (final k in d.characters)
                  (
                    symbol: k.symbol,
                    about: '${k.hanViet}: ${k.meaning}',
                    path: characterPath(JapaneseScript.kanji, k.symbol),
                  ),
              ],
            ),
            RelatedWords(
              lang: 'ja',
              words: [
                for (final v in d.related)
                  (id: v.id, text: v.written, meaning: v.meaning),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class JapanesePointView extends StatelessWidget {
  const JapanesePointView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Furigana(
    builder: (spans, toggle) => StudyScript(
      spans: spans,
      child: EntryView<LibraryEntry<JapanesePoint>>(
        lang: 'ja',
        kind: LibraryKind.grammar,
        id: id,
        parse: (json) => LibraryEntry.fromJson(json, japanesePoint, _link),
        entry: (e) => e,
        tools: toggle,
        card: (e) => JapanesePointCard(e.item),
      ),
    ),
  );
}

class JapanesePracticePage extends StatelessWidget {
  const JapanesePracticePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Furigana(
    builder: (spans, _) => PointPracticePage(lang: 'ja', id: id, spans: spans),
  );
}

/// The front has no reading above kanji: that would give the answer away.
class JapaneseReviewPage extends StatelessWidget {
  const JapaneseReviewPage({super.key});

  @override
  Widget build(BuildContext context) => Furigana(
    builder: (spans, _) => ReviewPage<JapaneseWord, JapanesePoint>(
      lang: 'ja',
      word: japaneseWord,
      point: japanesePoint,
      spans: spans,
      faces: (l10n, card) {
        if (card.word case final v?) {
          final reading = _reading(v);
          return (
            front: ReviewPrompt(v.written),
            ask: reading.isEmpty
                ? l10n.reviewAskMeaning
                : l10n.reviewAskReading,
            hints: [
              if (reading.isNotEmpty)
                (label: l10n.jaReviewHint, view: Meaning(reading)),
            ],
            back: JapaneseWordCard(v),
          );
        }
        final g = card.point!;
        return (
          front: ReviewPrompt(g.pattern),
          ask: l10n.jaReviewAskPoint,
          hints: const [],
          back: JapanesePointCard(g),
        );
      },
    ),
  );
}
