import '../entities/app_language.dart';
import '../entities/learning_language.dart';
import '../entities/learning_skill.dart';

/// Source of the app's reference/lookup catalogs — display languages,
/// learning languages, and skill tracks. Implemented in the data layer
/// (mock seed today; back with a remote catalog endpoint later without
/// touching callers).
abstract class CatalogRepository {
  Future<List<AppLanguage>> fetchAppLanguages();

  Future<List<LearningLanguage>> fetchLearningLanguages();

  Future<List<LearningSkill>> fetchLearningSkills();
}
