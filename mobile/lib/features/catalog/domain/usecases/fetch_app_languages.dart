import 'package:dartz/dartz.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/failure.dart';
import '../entities/app_language.dart';
import '../repositories/catalog_repository.dart';

class FetchAppLanguagesUseCase extends UseCase<List<AppLanguage>, NoParams> {
  const FetchAppLanguagesUseCase(this._repository);

  final CatalogRepository _repository;

  @override
  Future<Either<Failure, List<AppLanguage>>> call(NoParams params) async {
    try {
      return Right(await _repository.fetchAppLanguages());
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
