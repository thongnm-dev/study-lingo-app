import '../../../../../core/stroke/geometry.dart';
import '../../../../../core/stroke/stroke_templates.dart';
import '../../../../../core/stroke/writing_check_cubit.dart';
import '../../../../../core/stroke/writing_result.dart';
import '../../domain/repositories/japanese_stroke_repository.dart';
import '../../domain/services/japanese_stroke_scorer.dart';

class JapaneseWritingCheckCubit extends WritingCheckCubit {
  JapaneseWritingCheckCubit(this._repository);

  final JapaneseStrokeRepository _repository;

  @override
  Future<StrokeTemplates> fetchTemplates() => _repository.fetchTemplates();

  @override
  WritingResult score(
    String char,
    List<Stroke> written,
    StrokeTemplates templates,
  ) => scoreJapanese(char, written, templates);
}
