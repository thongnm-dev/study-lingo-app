import '../../domain/entities/app_language.dart';
import '../../domain/entities/learning_language.dart';
import '../../domain/entities/learning_skill.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_local_data_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._dataSource);

  final CatalogLocalDataSource _dataSource;

  @override
  Future<List<AppLanguage>> fetchAppLanguages() =>
      _dataSource.getAppLanguages();

  @override
  Future<List<LearningLanguage>> fetchLearningLanguages() =>
      _dataSource.getLearningLanguages();

  @override
  Future<List<LearningSkill>> fetchLearningSkills() =>
      _dataSource.getLearningSkills();
}
