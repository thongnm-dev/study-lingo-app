import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:study_lingo/features/catalog/data/repositories/catalog_repository_impl.dart';

void main() {
  const repository = CatalogRepositoryImpl(MockCatalogDataSource());

  test('app languages cover vi, en and ja', () async {
    final languages = await repository.fetchAppLanguages();
    expect(languages.map((l) => l.code), containsAll(['vi', 'en', 'ja']));
  });

  test('learning languages cover en and ja', () async {
    final languages = await repository.fetchLearningLanguages();
    expect(languages.map((l) => l.code), containsAll(['en', 'ja']));
  });

  test('learning skills cover all five tracks', () async {
    final skills = await repository.fetchLearningSkills();
    expect(
      skills.map((s) => s.code),
      containsAll([
        'grammar',
        'vocabulary',
        'listeningSpeaking',
        'reading',
        'writing',
      ]),
    );
  });
}
