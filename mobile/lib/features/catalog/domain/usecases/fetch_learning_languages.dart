import 'package:dartz/dartz.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/failure.dart';
import '../entities/learning_language.dart';
import '../repositories/catalog_repository.dart';

class FetchLearningLanguagesUseCase
    extends UseCase<List<LearningLanguage>, NoParams> {
  const FetchLearningLanguagesUseCase(this._repository);

  final CatalogRepository _repository;

  @override
  Future<Either<Failure, List<LearningLanguage>>> call(NoParams params) async {
    try {
      return Right(await _repository.fetchLearningLanguages());
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
