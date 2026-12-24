import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../learning/domain/entities/library.dart';
import '../../learning/domain/entities/unit.dart';
import '../../learning/presentation/pages/practice_page.dart';
import '../../learning/presentation/pages/review_page.dart';
import '../../learning/presentation/widgets/library_view.dart';
import '../../learning/presentation/widgets/listen_button.dart';
import 'english_cards.dart';
import 'english_study.dart';

LessonLink _link(Json json) {
  final unit = EnglishUnit.fromJson(json);
  final chapter = json['chapterTitleVi'] as String;
  return LessonLink(
    unit: unit,
    title: unit.title,
    path: unit.path,
    group: (id: chapter, title: chapter),
  );
}

/// Words are grouped by lesson, grammar by chapter.
LessonLink _wordLink(Json json) {
  final LessonLink(:unit, :title, :path) = _link(json);
  return LessonLink(
    unit: unit,
    title: title,
    path: path,
    group: (id: unit.id, title: title),
  );
}

class EnglishVocabularyList extends StatelessWidget {
  const EnglishVocabularyList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LibraryView<EnglishWord>(
      lang: 'en',
      kind: LibraryKind.vocabulary,
      parse: englishWord,
      link: _wordLink,
      row: (v) => (text: v.word, reading: v.ipaUs, meaning: v.meaning),
      reading: l10n.enIpa,
      searchHelp: l10n.enSearchHelp,
    );
  }
}

class EnglishGrammarList extends StatelessWidget {
  const EnglishGrammarList({super.key});

  @override
  Widget build(BuildContext context) => LibraryView<EnglishPoint>(
    lang: 'en',
    kind: LibraryKind.grammar,
    parse: englishPoint,
    link: _link,
    row: (g) => (text: g.title, reading: '', meaning: g.usage),
    searchHelp: AppLocalizations.of(context).enSearchHelp,
  );
}

class EnglishWordView extends StatelessWidget {
  const EnglishWordView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => EntryView<LibraryEntry<EnglishWord>>(
    lang: 'en',
    kind: LibraryKind.vocabulary,
    id: id,
    parse: (json) => LibraryEntry.fromJson(json, englishWord, _wordLink),
    entry: (e) => e,
    card: (e) => EnglishWordCard(e.item),
  );
}

class EnglishPointView extends StatelessWidget {
  const EnglishPointView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => EntryView<LibraryEntry<EnglishPoint>>(
    lang: 'en',
    kind: LibraryKind.grammar,
    id: id,
    parse: (json) => LibraryEntry.fromJson(json, englishPoint, _link),
    entry: (e) => e,
    card: (e) => EnglishPointCard(e.item),
  );
}

class EnglishPracticePage extends StatelessWidget {
  const EnglishPracticePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) =>
      PointPracticePage(lang: 'en', id: id, spans: englishSpans);
}

class EnglishReviewPage extends StatelessWidget {
  const EnglishReviewPage({super.key});

  @override
  Widget build(BuildContext context) => ReviewPage<EnglishWord, EnglishPoint>(
    lang: 'en',
    word: englishWord,
    point: englishPoint,
    spans: englishSpans,
    faces: (l10n, card) {
      if (card.word case final v?) {
        return (
          front: Column(
            children: [
              ReviewPrompt(v.word),
              ListenButton(src: v.audio, auto: true),
            ],
          ),
          ask: l10n.reviewAskMeaning,
          hints: const [],
          back: EnglishWordCard(v),
        );
      }
      final g = card.point!;
      return (
        front: ReviewPrompt(g.title),
        ask: l10n.enReviewAskPoint,
        hints: const [],
        back: EnglishPointCard(g),
      );
    },
  );
}
