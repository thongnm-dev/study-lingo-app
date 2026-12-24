import '../../../../core/stroke/stroke_templates.dart';
import '../../../learning/domain/entities/unit.dart';
import '../../../learning/domain/repositories/study_repository.dart';
import '../domain/entities/character_strokes.dart';
import '../domain/repositories/japanese_stroke_repository.dart';

/// Model strokes from the server, kept while the app is open.
class ApiJapaneseStrokeRepository implements JapaneseStrokeRepository {
  ApiJapaneseStrokeRepository(this._repository);

  final StudyRepository _repository;

  /// Null for a character without data.
  final _known = <String, CharacterStrokes?>{};

  @override
  Future<Map<String, CharacterStrokes>> fetch(Iterable<String> symbols) async {
    final wanted = {
      for (final s in symbols)
        if (!_known.containsKey(s)) s,
    };
    if (wanted.isNotEmpty) {
      final json = await _repository.fetch(
        'ja',
        '/strokes?symbols=${Uri.encodeQueryComponent(wanted.join())}',
      );
      final chars = strokeTemplates(json['chars'] as Json);
      final rivals = json['rivals'] as Json;
      for (final s in wanted) {
        _known[s] = switch (chars[s]) {
          final model? => CharacterStrokes(
            version: json['version'] as String,
            model: model,
            rivals: {for (final r in strings(rivals[s])) r: chars[r]!},
          ),
          null => null,
        };
      }
    }
    return {for (final s in symbols) s: ?_known[s]};
  }
}
