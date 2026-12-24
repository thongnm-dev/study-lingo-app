import 'dart:convert';
import 'dart:io';

import 'package:study_lingo/core/stroke/geometry.dart';
import 'package:study_lingo/core/stroke/stroke_templates.dart';
import 'package:study_lingo/features/learning/domain/entities/unit.dart';

final Json _file =
    jsonDecode(
          File('../web/packages/stroke-ja/data/trial.json').readAsStringSync(),
        )
        as Json;

/// Real model strokes of a few characters.
final StrokeTemplates japaneseStrokes = strokeTemplates(_file['chars'] as Json);

List<Stroke> strokesOf(String symbol) => japaneseStrokes[symbol]!;

/// The Japanese script part of the fake server: a few kana and two kanji.
class FakeScript {
  /// Ids of characters in the review schedule.
  final learned = <String>{};

  /// Due cards as (character, kind).
  final due = <(String, String)>[];

  /// Bodies posted, by path.
  final posted = <(String, Json)>[];

  bool passTest = true;

  static const _kana = [
    ('あ', 'a', 'basic', 'a', 'a'),
    ('き', 'ki', 'basic', 'ka', 'i'),
    ('さ', 'sa', 'basic', 'sa', 'a'),
    ('ぬ', 'nu', 'basic', 'na', 'u'),
    ('きゃ', 'kya', 'combo', 'kya', 'a'),
    ('シ', 'shi', 'basic', 'sa', 'i'),
    ('ソ', 'so', 'basic', 'sa', 'o'),
  ];

  Json _state(String id) {
    final card = learned.contains(id)
        ? {'dueAt': DateTime.now().toIso8601String(), 'strength': 1}
        : null;
    return {'read': card, 'write': card};
  }

  List<Json> get kana => [
    for (final (symbol, romaji, group, row, column) in _kana)
      {
        'id': 'kana-$symbol',
        'script': 'シソ'.contains(symbol) ? 'katakana' : 'hiragana',
        'symbol': symbol,
        'romaji': romaji,
        'group': group,
        'row': row,
        'column': column,
        'mnemonicVi': '',
        'audio': '',
        'cards': _state('kana-$symbol'),
        'words': [
          if (symbol == 'あ')
            {
              'id': 'v1',
              'written': 'あか',
              'kana': 'あか',
              'vi': 'màu đỏ',
              'audio': '',
            },
        ],
      },
  ];

  List<Json> kanji(Json lesson) => [
    for (final (symbol, hanViet, vi, strokes, on, kun) in const [
      ('日', 'nhật', 'mặt trời, ngày', 4, ['ニチ'], ['ひ']),
      ('本', 'bản', 'sách, gốc', 5, ['ホン'], <String>[]),
    ])
      {
        'id': 'kanji-$symbol',
        'symbol': symbol,
        'vi': vi,
        'hanViet': hanViet,
        'radical': symbol,
        'strokeCount': strokes,
        'on': on,
        'kun': kun,
        'cards': _state('kanji-$symbol'),
        'words': <Json>[],
        'lesson': lesson,
        'search': '$symbol | ${hanViet == 'nhật' ? 'nhat' : 'ban'}',
      },
  ];

  Json? fetch(String path, Json lesson) {
    if (path.startsWith('/strokes?')) {
      final symbols = Uri.parse(path).queryParameters['symbols']!;
      return {
        'version': 'ja-1',
        'rivals': {
          if (symbols.contains('さ')) 'さ': ['き'],
        },
        'chars': {
          for (final c in {...symbols.split(''), 'き'})
            c: ?(_file['chars'] as Json)[c],
        },
      };
    }
    return switch (path) {
      '/kana' => {'items': kana},
      '/kanji' => {'level': 'N5', 'items': kanji(lesson)},
      '/script/reviews/due' => _due(lesson),
      '/kana-test' => {
        'questions': [
          for (final k in kana.take(2))
            {
              'itemId': k['id'],
              'script': k['script'],
              'symbol': k['symbol'],
              'options': ['a', 'ki'],
            },
        ],
      },
      _ => null,
    };
  }

  Json _due(Json lesson) {
    final all = [...kana, ...kanji(lesson)];
    int count(String script) => due
        .where(
          (d) =>
              (all.firstWhere((c) => c['symbol'] == d.$1)['script'] ??
                  'kanji') ==
              script,
        )
        .length;
    return {
      'total': due.length,
      'counts': {
        for (final s in ['hiragana', 'katakana', 'kanji']) s: count(s),
      },
      'nextAt': null,
      'cards': [
        for (final (symbol, kind) in due)
          () {
            final c = all.firstWhere((c) => c['symbol'] == symbol);
            final isKana = c['romaji'] != null;
            final answer = isKana ? c['romaji'] : '${c['hanViet']}: ${c['vi']}';
            return {
              'cardId': 'card-$symbol-$kind',
              'kind': kind,
              'days': [1, 2, 3, 8],
              'kana': isKana ? c : null,
              'kanji': isKana ? null : c,
              'reading': kind == 'read'
                  ? {
                      'options': ['khác', answer],
                      'answer': answer,
                    }
                  : null,
            };
          }(),
      ],
    };
  }

  Json post(String path, Json body) {
    posted.add((path, body));
    if (path == '/handwriting' && body['passed'] as bool) {
      learned.add(body['itemId'] as String);
    }
    return path == '/kana-test'
        ? {'passed': passTest, 'correct': passTest ? 2 : 0, 'total': 2}
        : const {};
  }
}
