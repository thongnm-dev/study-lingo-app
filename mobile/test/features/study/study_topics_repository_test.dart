import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:study_lingo/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:study_lingo/features/study/data/datasources/study_topics_local_data_source.dart';
import 'package:study_lingo/features/study/data/repositories/study_topics_repository_impl.dart';

void main() {
  const repository = StudyTopicsRepositoryImpl(InMemoryStudyTopicsDataSource());
  const catalog = CatalogRepositoryImpl(MockCatalogDataSource());

  test('English topics are tagged with the English language', () async {
    final languages = await catalog.fetchLearningLanguages();
    final english = languages.firstWhere((l) => l.code == 'en');
    final topics = await repository.fetchTopics(english);
    expect(topics, isNotEmpty);
    expect(topics.every((t) => t.languageCode == 'en'), isTrue);
    expect(topics.map((t) => t.id), contains('en_daily_conversation'));
  });

  test('Japanese topics are tagged with the Japanese language', () async {
    final languages = await catalog.fetchLearningLanguages();
    final japanese = languages.firstWhere((l) => l.code == 'ja');
    final topics = await repository.fetchTopics(japanese);
    expect(topics, isNotEmpty);
    expect(topics.every((t) => t.languageCode == 'ja'), isTrue);
    expect(topics.map((t) => t.id), contains('ja_daily_conversation'));
  });

  test('every topic resolves to at least one lesson', () async {
    final languages = await catalog.fetchLearningLanguages();
    for (final language in languages) {
      final topics = await repository.fetchTopics(language);
      for (final topic in topics) {
        final lessons = await repository.fetchLessons(topic.id);
        expect(
          lessons,
          isNotEmpty,
          reason: 'topic ${topic.id} should have lessons',
        );
        expect(lessons.every((l) => l.topicId == topic.id), isTrue);
        expect(lessons.every((l) => l.questions.isNotEmpty), isTrue);
      }
    }
  });
}
