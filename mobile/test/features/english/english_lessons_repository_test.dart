import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:study_lingo/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:study_lingo/features/english/lessons/data/datasources/english_lessons_local_data_source.dart';
import 'package:study_lingo/features/english/lessons/data/repositories/english_lessons_repository_impl.dart';

void main() {
  const repository = EnglishLessonsRepositoryImpl(
    InMemoryEnglishLessonsDataSource(),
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

  group('English lesson content', () {
    test('greetings lesson has English answer options', () async {
      final lessons = await repository.fetchLessons('t_greetings');
      final firstQuestion = lessons.first.questions.first;
      expect(firstQuestion.options[firstQuestion.correctIndex], 'Good morning');
    });
  });

  group('practice lesson', () {
    test('mixes questions breadth-first, capped at 8', () async {
      final practice = await repository.fetchPracticeLesson();
      expect(practice.id, 'practice');
      expect(practice.questions.length, 8);
      final first = practice.questions.first;
      expect(first.options[first.correctIndex], 'Good morning');
    });
  });
}
