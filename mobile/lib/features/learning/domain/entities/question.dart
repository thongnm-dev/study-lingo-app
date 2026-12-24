import 'package:equatable/equatable.dart';

import 'unit.dart';

enum QuestionType {
  choice,
  tone,
  fill,
  match,
  order,
  speak,
  writeHanzi;

  static QuestionType parse(String name) =>
      name == 'write_hanzi' ? writeHanzi : values.byName(name);

  /// The learner judges these, so they don't count toward the score.
  bool get selfAssessed => this == speak || this == writeHanzi;
}

/// Both keys and given answers, in the shape of the API: `choice`, `text`,
/// `accept`, `pairs`, `order`, `selfRating` or `passed`, by question type.
typedef Answer = Map<String, dynamic>;

class AudioClip extends Equatable {
  AudioClip.fromJson(Json json)
    : text = json['text'] as String,
      src = json['src'] as String? ?? '';

  final String text;

  /// Empty until there is a recording.
  final String src;

  @override
  List<Object?> get props => [text, src];
}

class Question extends Equatable {
  Question.fromJson(Json json)
    : id = json['id'] as String,
      practice = json['stage'] == 'practice',
      type = QuestionType.parse(json['type'] as String),
      _prompt = json['prompt'] as Json,
      key = json['answer'] as Json,
      explain = json['explainVi'] as String;

  final String id;

  /// Whether it is an exercise with hints, before the final test.
  final bool practice;
  final QuestionType type;
  final Json _prompt;
  final Answer key;
  final String explain;

  String get ask => _prompt['promptVi'] as String;
  String? get text => _prompt['text'] as String?;
  String? get hint => _prompt['hintVi'] as String?;
  String? get hanzi => _prompt['hanzi'] as String?;
  List<String> get options => strings(_prompt['options']);
  List<String> get left => strings(_prompt['left']);
  List<String> get right => strings(_prompt['right']);
  List<String> get tokens => strings(_prompt['tokens']);

  /// What to listen for when judging oneself.
  List<String> get checks => strings(_prompt['checkVi']);
  AudioClip? get audio => switch (_prompt['audio']) {
    final Json json => AudioClip.fromJson(json),
    _ => null,
  };

  @override
  List<Object?> get props => [id, practice, type, _prompt, key, explain];
}
