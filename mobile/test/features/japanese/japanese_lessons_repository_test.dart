import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:study_lingo/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:study_lingo/features/japanese/lessons/data/datasources/japanese_lessons_local_data_source.dart';
import 'package:study_lingo/features/japanese/lessons/data/repositories/japanese_lessons_repository_impl.dart';

void main() {
  const repository = JapaneseLessonsRepositoryImpl(
    InMemoryJapaneseLessonsDataSource(),
  );
  const catalog = CatalogRepositoryImpl(MockCatalogDataSource());

  group('topics by skill', () {
    test('vocabulary returns its three topics', () async {
      final skills = await catalog.fetchLearningSkills();
      final vocabulary = skills.firstWhere((s) => s.code == 'vocabulary');
      final topics = await repository.fetchTopics(vocabulary);
      expect(topics.map((t) => t.id), ['t_greetings', 't_food', 't_travel']);
    });

    test('every skill has at least one topic', () async {
      final skills = await catalog.fetchLearningSkills();
      for (final skill in skills) {
        final topics = await repository.fetchTopics(skill);
        expect(
          topics,
          isNotEmpty,
          reason: 'skill ${skill.code} should have topics',
        );
        expect(topics.every((t) => t.skillCode == skill.code), isTrue);
      }
    });
  });

  group('Japanese lesson content', () {
    test('greetings lesson has Japanese answer options', () async {
      final lessons = await repository.fetchLessons('t_greetings');
      final firstQuestion = lessons.first.questions.first;
      expect(firstQuestion.options[firstQuestion.correctIndex], 'おはよう');
    });
  });

  group('practice lesson', () {
    test('mixes questions breadth-first, capped at 8', () async {
      final practice = await repository.fetchPracticeLesson();
      expect(practice.id, 'practice');
      expect(practice.questions.length, 8);
      final first = practice.questions.first;
      expect(first.options[first.correctIndex], 'おはよう');
    });
  });
}
