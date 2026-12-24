import 'package:equatable/equatable.dart';

/// A kanji entry for the learning feature: the character plus its Sino-
/// Vietnamese reading, its meaning in Vietnamese and English,
/// on'yomi / kun'yomi readings, and one example word.
class Kanji extends Equatable {
  const Kanji({
    required this.glyph,
    required this.hanViet,
    required this.meaningVi,
    required this.meaning,
    required this.onyomi,
    required this.kunyomi,
    required this.exampleWord,
    required this.exampleReading,
    required this.exampleMeaning,
    required this.exampleMeaningVi,
  });

  final String glyph;

  /// Sino-Vietnamese reading, which many Vietnamese words share.
  final String hanViet;
  final String meaningVi;
  final String meaning;

  /// On'yomi (Chinese-derived reading), in katakana by convention.
  final String onyomi;

  /// Kun'yomi (native Japanese reading), in hiragana by convention.
  final String kunyomi;

  final String exampleWord;
  final String exampleReading;
  final String exampleMeaning;
  final String exampleMeaningVi;

  /// Meaning for a display language. English serves every language but
  /// Vietnamese.
  String meaningIn(String languageCode) =>
      languageCode == 'vi' ? meaningVi : meaning;

  String exampleMeaningIn(String languageCode) =>
      languageCode == 'vi' ? exampleMeaningVi : exampleMeaning;

  @override
  List<Object?> get props => [
    glyph,
    hanViet,
    meaningVi,
    meaning,
    onyomi,
    kunyomi,
    exampleWord,
    exampleReading,
    exampleMeaning,
    exampleMeaningVi,
  ];
}
