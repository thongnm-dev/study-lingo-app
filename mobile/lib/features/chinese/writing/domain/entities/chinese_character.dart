import 'package:equatable/equatable.dart';

/// A simplified Chinese character to practise writing.
class ChineseCharacter extends Equatable {
  const ChineseCharacter({
    required this.glyph,
    required this.pinyin,
    required this.meaning,
  });

  final String glyph;
  final String pinyin;

  /// Vietnamese gloss.
  final String meaning;

  @override
  List<Object?> get props => [glyph, pinyin, meaning];
}
