import '../../../../../core/stroke/geometry.dart';
import '../../../../../core/stroke/stroke_templates.dart';

/// The model strokes of one character and of those it is confused with.
class CharacterStrokes {
  const CharacterStrokes({
    required this.version,
    required this.model,
    required this.rivals,
  });

  final String version;
  final List<Stroke> model;
  final StrokeTemplates rivals;
}
