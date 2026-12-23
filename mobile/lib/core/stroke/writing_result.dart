import 'package:equatable/equatable.dart';

/// Problems a scorer can report. All but [offset] fail the character.
enum WritingIssueKind {
  missing,
  extra,
  wrongOrder,
  reversed,
  shape,
  lookalike,

  /// A stroke sits slightly off; advice only.
  offset,
}

class WritingIssue extends Equatable {
  const WritingIssue(
    this.kind, {
    this.written = const [],
    this.template = const [],
    this.char,
  });

  final WritingIssueKind kind;

  /// Strokes concerned, in the learner's writing order, from 0.
  final List<int> written;

  /// Strokes concerned, in the template's order, from 0.
  final List<int> template;

  /// The character it looks like, for [WritingIssueKind.lookalike].
  final String? char;

  @override
  List<Object?> get props => [kind, written, template, char];
}

class WritingResult extends Equatable {
  const WritingResult(this.issues);

  final List<WritingIssue> issues;

  bool get accepted => issues.every((i) => i.kind == WritingIssueKind.offset);

  @override
  List<Object?> get props => [issues];
}
