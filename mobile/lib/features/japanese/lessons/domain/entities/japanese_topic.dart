import 'package:equatable/equatable.dart';

/// A theme that groups Japanese lessons (e.g. 挨拶, 食べ物, 旅行) within a
/// skill track (`LearningSkill.code` — grammar, vocabulary, …). The topics
/// page lists a skill's topics; tapping one drills into its lessons.
class JapaneseTopic extends Equatable {
  const JapaneseTopic({
    required this.id,
    required this.skillCode,
    required this.title,
    required this.emoji,
    required this.lessonCount,
  });

  final String id;

  /// Which skill track this topic belongs to — matches `LearningSkill.code`
  /// from the catalog, not an embedded object (skills are DB-configured).
  final String skillCode;
  final String title;

  /// A leading glyph for the topic card. Swap for an asset/icon later.
  final String emoji;
  final int lessonCount;

  @override
  List<Object?> get props => [id, skillCode, title, emoji, lessonCount];
}
