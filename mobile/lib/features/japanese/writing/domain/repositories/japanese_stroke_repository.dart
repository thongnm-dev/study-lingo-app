import '../../../../../core/stroke/stroke_templates.dart';

/// Model strokes for the Japanese characters that can be checked.
abstract class JapaneseStrokeRepository {
  Future<StrokeTemplates> fetchTemplates();
}
