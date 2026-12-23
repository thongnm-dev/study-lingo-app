import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/core/stroke/geometry.dart';
import 'package:study_lingo/core/stroke/stroke_templates.dart';
import 'package:study_lingo/core/stroke/writing_result.dart';
import 'package:study_lingo/features/chinese/writing/domain/services/chinese_stroke_scorer.dart';
import 'package:study_lingo/features/japanese/writing/domain/services/japanese_stroke_scorer.dart';

/// The web scores handwriting in TypeScript, the app in Dart. These cases come
/// from the TypeScript side: `node tools/stroke-trial/export-cases.ts` in
/// `langloop/src`.
const _kinds = {
  'thieu-net': WritingIssueKind.missing,
  'thua-net': WritingIssueKind.extra,
  'sai-thu-tu': WritingIssueKind.wrongOrder,
  'sai-huong': WritingIssueKind.reversed,
  'chua-giong': WritingIssueKind.shape,
  'giong-chu-khac': WritingIssueKind.lookalike,
  'lech-vi-tri': WritingIssueKind.offset,
};

List<int> _indexes(Object? v) => switch (v) {
  null => const [],
  final int i => [i],
  _ => (v as List).cast<int>(),
};

void main() {
  final templates = {
    for (final lang in ['ja', 'zh'])
      lang: parseStrokeTemplates(
        File('assets/strokes/$lang/trial.json').readAsStringSync(),
      ),
  };
  final cases =
      jsonDecode(File('test/fixtures/stroke_cases.json').readAsStringSync())
          as List;

  test('gives the same verdict as the TypeScript scorer', () {
    expect(cases, hasLength(greaterThan(200)));
    for (final (i, c as Map<String, dynamic>) in cases.indexed) {
      final lang = c['lang'] as String, char = c['char'] as String;
      final List<Stroke> written = [
        for (final s in c['written'] as List)
          [
            for (final p in s as List)
              Point(
                ((p as List)[0] as num).toDouble(),
                (p[1] as num).toDouble(),
              ),
          ],
      ];
      final expected = [
        for (final issue in (c['issues'] as List).cast<Map<String, dynamic>>())
          WritingIssue(
            _kinds[issue['kind']]!,
            written: _indexes(issue['written']),
            template: _indexes(issue['template']),
            char: issue['char'] as String?,
          ),
      ];
      final score = lang == 'ja' ? scoreJapanese : scoreChinese;
      final result = score(char, written, templates[lang]!);
      expect(result.issues, expected, reason: 'case $i: $lang $char');
      expect(result.accepted, c['accepted'], reason: 'case $i: $lang $char');
    }
  });

  test('accepts every model character', () {
    for (final MapEntry(key: lang, value: chars) in templates.entries) {
      final score = lang == 'ja' ? scoreJapanese : scoreChinese;
      for (final char in chars.keys) {
        expect(score(char, chars[char]!, chars).issues, isEmpty, reason: char);
      }
    }
  });

  test('app and web share the same stroke data', () {
    for (final lang in templates.keys) {
      expect(
        File('assets/strokes/$lang/trial.json').readAsStringSync(),
        File(
          '../langloop/src/packages/stroke-$lang/data/trial.json',
        ).readAsStringSync(),
      );
    }
  });
}
