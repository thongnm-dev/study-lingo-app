import 'package:flutter/services.dart';

import '../../../../../core/stroke/stroke_templates.dart';
import '../../domain/repositories/japanese_stroke_repository.dart';

/// Reads the trial strokes bundled with the app.
class AssetJapaneseStrokeRepository implements JapaneseStrokeRepository {
  const AssetJapaneseStrokeRepository();

  @override
  Future<StrokeTemplates> fetchTemplates() async => parseStrokeTemplates(
    await rootBundle.loadString('assets/strokes/ja/trial.json'),
  );
}
