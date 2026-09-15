import 'package:dartz/dartz.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/failure.dart';
import '../entities/learning_skill.dart';
import '../repositories/catalog_repository.dart';

class FetchLearningSkillsUseCase
    extends UseCase<List<LearningSkill>, NoParams> {
  const FetchLearningSkillsUseCase(this._repository);

  final CatalogRepository _repository;

  @override
  Future<Either<Failure, List<LearningSkill>>> call(NoParams params) async {
    try {
      return Right(await _repository.fetchLearningSkills());
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
