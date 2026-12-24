import '../../../../learning/domain/entities/library.dart';
import '../../../../learning/domain/entities/unit.dart';
import '../../../study/japanese_study.dart';
import 'japanese_script.dart';

typedef ExampleWord = ({
  String id,
  String written,
  String kana,
  String meaning,
  String audio,
});

ReviewState? _review(Object? json) =>
    json == null ? null : ReviewState.fromJson(json as Json);

/// A character of the chart or the kanji list. Reading and writing it are
/// remembered separately.
sealed class JapaneseCharacter {
  JapaneseCharacter.fromJson(Json json)
    : id = json['id'] as String,
      symbol = json['symbol'] as String,
      read = _review((json['cards'] as Json)['read']),
      write = _review((json['cards'] as Json)['write']),
      words = listOf(
        json['words'],
        (w) => (
          id: w['id'] as String,
          written: w['written'] as String,
          kana: w['kana'] as String,
          meaning: w['vi'] as String,
          audio: w['audio'] as String? ?? '',
        ),
      );

  final String id;
  final String symbol;

  /// Null while the character was not learned.
  final ReviewState? read;
  final ReviewState? write;
  final List<ExampleWord> words;

  JapaneseScript get script;
  String get audio => '';
}

enum KanaGroup { basic, voiced, combo, loanword }

class KanaEntry extends JapaneseCharacter {
  KanaEntry.fromJson(super.json)
    : script = JapaneseScript.values.byName(json['script'] as String),
      romaji = json['romaji'] as String,
      group = KanaGroup.values.byName(json['group'] as String),
      row = json['row'] as String,
      column = json['column'] as String,
      mnemonic = json['mnemonicVi'] as String? ?? '',
      audio = json['audio'] as String? ?? '',
      super.fromJson();

  @override
  final JapaneseScript script;
  @override
  final String audio;
  final String romaji;
  final KanaGroup group;
  final String row;

  /// The vowel, from a to o.
  final String column;
  final String mnemonic;

  static List<KanaEntry> list(Json json) =>
      listOf(json['items'], KanaEntry.fromJson);
}

class KanjiEntry extends JapaneseCharacter {
  KanjiEntry.fromJson(super.json)
    : kanji = japaneseKanji(json),
      lesson = JapaneseUnit.fromJson(json['lesson'] as Json),
      search = json['search'] as String,
      super.fromJson();

  final JapaneseKanji kanji;
  final JapaneseUnit lesson;
  final String search;

  @override
  JapaneseScript get script => JapaneseScript.kanji;
}

typedef KanjiLevel = ({String level, List<KanjiEntry> items});

KanjiLevel kanjiLevel(Json json) => (
  level: json['level'] as String,
  items: listOf(json['items'], KanjiEntry.fromJson),
);

/// A combined sound such as きゃ is written as two characters.
bool isWritable(String symbol) => symbol.runes.length == 1;

final _small = RegExp('[ぁぃぅぇぉゃゅょァィゥェォャュョ]');

/// The characters to practice for [symbol]. A small ゃ is written like や.
List<String> writtenParts(String symbol) => isWritable(symbol)
    ? [symbol]
    : [
        for (final c in symbol.split(''))
          _small.hasMatch(c) ? String.fromCharCode(c.codeUnitAt(0) + 1) : c,
      ];

int learnedCount(Iterable<JapaneseCharacter> list) =>
    list.where((c) => c.read != null).length;

/// Groups the characters into the rows of the chart, in its order.
List<List<KanaEntry>> kanaRows(Iterable<KanaEntry> list) {
  final rows = <List<KanaEntry>>[];
  for (final k in list) {
    if (rows.isEmpty || rows.last.last.row != k.row) rows.add([]);
    rows.last.add(k);
  }
  return rows;
}

/// The row to practice next: the first with a character never written, or the
/// first of all once every one was.
List<KanaEntry> nextRow(Iterable<KanaEntry> list) {
  final rows = kanaRows(list.where((k) => isWritable(k.symbol)));
  return rows.where((r) => r.any((k) => k.write == null)).firstOrNull ??
      rows.firstOrNull ??
      const [];
}

/// The character with the same sound in the other script.
KanaEntry? sameSound(KanaEntry k, Iterable<KanaEntry> all) => all
    .where(
      (o) =>
          o.script != k.script &&
          o.group == k.group &&
          o.row == k.row &&
          o.column == k.column,
    )
    .firstOrNull;

/// How many characters of each script wait for review.
class ScriptDue {
  ScriptDue.fromJson(Json json)
    : total = json['total'] as int,
      counts = {
        for (final script in JapaneseScript.values)
          script: (json['counts'] as Json)[script.name] as int,
      },
      nextAt = switch (json['nextAt']) {
        final String at => DateTime.parse(at),
        _ => null,
      },
      cards = listOf(json['cards'], ScriptCard.fromJson);

  final int total;
  final Map<JapaneseScript, int> counts;
  final DateTime? nextAt;

  /// The cards of one sitting.
  final List<ScriptCard> cards;

  String get text => [
    for (final MapEntry(key: script, value: count) in counts.entries)
      if (count > 0) '$count ${script.label}',
  ].join(', ');
}

/// One character to read or to write from memory.
class ScriptCard {
  ScriptCard.fromJson(Json json)
    : id = json['cardId'] as String,
      kana = switch (json['kana']) {
        final Json k => japaneseKana(k),
        _ => null,
      },
      kanji = switch (json['kanji']) {
        final Json k => japaneseKanji(k),
        _ => null,
      },
      script = JapaneseScript.values.byName(
        (json['kana'] as Json?)?['script'] as String? ?? 'kanji',
      ),
      options = strings((json['reading'] as Json?)?['options']),
      answer = (json['reading'] as Json?)?['answer'] as String?;

  final String id;
  final JapaneseKana? kana;
  final JapaneseKanji? kanji;
  final JapaneseScript script;

  /// Readings to choose from. Empty when the character has to be written.
  final List<String> options;
  final String? answer;

  bool get isWriting => answer == null;
  String get symbol => kana?.symbol ?? kanji!.symbol;
}
