import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/core/stroke/geometry.dart';
import 'package:study_lingo/core/stroke/stroke_templates.dart';
import 'package:study_lingo/core/stroke/writing_result.dart';
import 'package:study_lingo/features/chinese/writing/domain/services/chinese_stroke_scorer.dart';
import 'package:study_lingo/features/japanese/writing/domain/services/japanese_stroke_scorer.dart';
import 'package:study_lingo/features/japanese/writing/domain/services/stroke_trace.dart';

/// The web scores handwriting in TypeScript, the app in Dart. These cases come
/// from the TypeScript side: `node tools/stroke-trial/export-cases.ts` in
/// `web`, with the paths of the two fixtures.
const _kinds = {
  'thieu-net': WritingIssueKind.missing,
  'thua-net': WritingIssueKind.extra,
  'sai-thu-tu': WritingIssueKind.wrongOrder,
  'sai-huong': WritingIssueKind.reversed,
  'chua-giong': WritingIssueKind.shape,
  'giong-chu-khac': WritingIssueKind.lookalike,
  'lech-vi-tri': WritingIssueKind.offset,
};

/// The Japanese characters confused with each other in these cases.
const _rivals = {
  'シ': ['ツ'],
  'ツ': ['シ'],
  'ソ': ['ン'],
  'ン': ['ソ'],
  'ね': ['わ', 'れ'],
  'れ': ['わ'],
  'わ': ['れ'],
  'ぬ': ['め'],
  'め': ['ぬ'],
  'さ': ['ち'],
  'ち': ['さ'],
  '本': ['未'],
  '未': ['末'],
  '末': ['未'],
};

const _traces = {
  'dung': TraceKind.right,
  'sai-thu-tu': TraceKind.wrongOrder,
  'sai-huong': TraceKind.reversed,
  'chua-sat': TraceKind.tooFar,
};

Stroke _points(Object? stroke) => [
  for (final p in stroke as List)
    Point(((p as List)[0] as num).toDouble(), (p[1] as num).toDouble()),
];

List<int> _indexes(Object? v) => switch (v) {
  null => const [],
  final int i => [i],
  _ => (v as List).cast<int>(),
};

void main() {
  final templates = {
    for (final lang in ['ja', 'zh'])
      lang: parseStrokeTemplates(
        File('../web/packages/stroke-$lang/data/trial.json').readAsStringSync(),
      ),
  };

  WritingResult score(String lang, String char, List<Stroke> written) {
    final data = templates[lang]!;
    return lang == 'ja'
        ? scoreJapanese(written, data[char]!, {
            for (final r in _rivals[char] ?? const <String>[]) r: data[r]!,
          })
        : scoreChinese(char, written, data);
  }

  final cases =
      jsonDecode(File('test/fixtures/stroke_cases.json').readAsStringSync())
          as List;

  test('gives the same verdict as the TypeScript scorer', () {
    expect(cases, hasLength(greaterThan(200)));
    for (final (i, c as Map<String, dynamic>) in cases.indexed) {
      final lang = c['lang'] as String, char = c['char'] as String;
      final written = [for (final s in c['written'] as List) _points(s)];
      final expected = [
        for (final issue in (c['issues'] as List).cast<Map<String, dynamic>>())
          WritingIssue(
            _kinds[issue['kind']]!,
            written: _indexes(issue['written']),
            template: _indexes(issue['template']),
            char: issue['char'] as String?,
          ),
      ];
      final result = score(lang, char, written);
      expect(result.issues, expected, reason: 'case $i: $lang $char');
      expect(result.accepted, c['accepted'], reason: 'case $i: $lang $char');
    }
  });

  test('accepts every model character', () {
    for (final MapEntry(key: lang, value: chars) in templates.entries) {
      for (final char in chars.keys) {
        expect(score(lang, char, chars[char]!).issues, isEmpty, reason: char);
      }
    }
  });

  test('says the same about traced strokes as the TypeScript code', () {
    final traces =
        jsonDecode(File('test/fixtures/trace_cases.json').readAsStringSync())
            as List;
    expect(traces, hasLength(greaterThan(200)));
    for (final (i, c as Map<String, dynamic>) in traces.indexed) {
      final expected = c['result'] as Map<String, dynamic>;
      expect(
        traceJapanese(
          _points(c['written']),
          templates['ja']![c['char']]!,
          c['index'] as int,
        ),
        StrokeTrace(
          _traces[expected['kind']]!,
          template: expected['template'] as int?,
        ),
        reason: 'case $i: ${c['char']}',
      );
    }
  });

  test('app and web share the same Chinese stroke data', () {
    expect(
      File('assets/strokes/zh/trial.json').readAsStringSync(),
      File('../web/packages/stroke-zh/data/trial.json').readAsStringSync(),
    );
  });
}
