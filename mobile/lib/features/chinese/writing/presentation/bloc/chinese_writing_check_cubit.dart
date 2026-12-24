import '../../../../../core/stroke/geometry.dart';
import '../../../../../core/stroke/stroke_templates.dart';
import '../../../../../core/stroke/writing_check_cubit.dart';
import '../../../../../core/stroke/writing_result.dart';
import '../../domain/repositories/chinese_writing_repository.dart';
import '../../domain/services/chinese_stroke_scorer.dart';

class ChineseWritingCheckCubit extends WritingCheckCubit {
  ChineseWritingCheckCubit(this._repository);

  final ChineseWritingRepository _repository;

  @override
  Future<StrokeTemplates> fetchTemplates() => _repository.fetchTemplates();

  @override
  WritingResult score(
    String char,
    List<Stroke> written,
    StrokeTemplates templates,
  ) => scoreChinese(char, written, templates);
}
