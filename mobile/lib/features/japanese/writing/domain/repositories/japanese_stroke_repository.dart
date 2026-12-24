import '../entities/character_strokes.dart';

abstract class JapaneseStrokeRepository {
  /// Strokes by character, without those that have no data. Throws an
  /// `AuthException` when they can't be loaded.
  Future<Map<String, CharacterStrokes>> fetch(Iterable<String> symbols);
}
