import '../../../../../core/stroke/stroke_templates.dart';
import '../entities/chinese_character.dart';

/// Practice characters and their model strokes.
abstract class ChineseWritingRepository {
  Future<List<ChineseCharacter>> fetchCharacters();

  Future<StrokeTemplates> fetchTemplates();
}
