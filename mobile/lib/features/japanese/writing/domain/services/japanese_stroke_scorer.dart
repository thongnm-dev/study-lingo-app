import '../../../../../core/stroke/geometry.dart';
import '../../../../../core/stroke/measure.dart';
import '../../../../../core/stroke/stroke_templates.dart';
import '../../../../../core/stroke/writing_result.dart';

// Trial thresholds (docs trial 0.2), tuned on simulated writers only.
const _reorderGain = 0.05;
const _reversedGain = 0.04;
const _maxShape = 0.1;
const _minLength = 0.4;
const _maxLength = 2.2;
const _rivalMargin = 0.004;
const _maxOffset = 0.12;

/// Easily confused characters, told apart by which model fits better.
const _lookalikes = {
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

/// Scores one Japanese character (kana or kanji). [char] must be in [templates]. Must give the same verdicts as `stroke-ja` on the web.
WritingResult scoreJapanese(
  String char,
  List<Stroke> written,
  StrokeTemplates templates,
) {
  final m = measure(written, templates[char]!);
  final issues = <WritingIssue>[
    if (m.missing.isNotEmpty)
      WritingIssue(WritingIssueKind.missing, template: m.missing),
    if (m.extra.isNotEmpty)
      WritingIssue(WritingIssueKind.extra, written: m.extra),
  ];

  final wrongOrder = m.reorderGain > _reorderGain;
  for (final s in m.strokes) {
    void report(WritingIssueKind kind) => issues.add(
      WritingIssue(kind, written: [s.written], template: [s.template]),
    );
    if (wrongOrder && s.written != s.template) {
      report(WritingIssueKind.wrongOrder);
    }
    if (s.reversedGain > _reversedGain) report(WritingIssueKind.reversed);
    if (s.shape > _maxShape ||
        s.lengthRatio < _minLength ||
        s.lengthRatio > _maxLength) {
      report(WritingIssueKind.shape);
    } else if (s.offset > _maxOffset) {
      report(WritingIssueKind.offset);
    }
  }

  var closest = m.fit - _rivalMargin;
  String? lookalike;
  for (final other in _lookalikes[char] ?? const <String>[]) {
    final fit = measure(written, templates[other]!).fit;
    if (fit < closest) {
      closest = fit;
      lookalike = other;
    }
  }
  if (lookalike != null) {
    issues.add(WritingIssue(WritingIssueKind.lookalike, char: lookalike));
  }
  return WritingResult(issues);
}
