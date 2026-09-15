import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_lingo/core/utils/failure.dart';
import 'package:study_lingo/features/catalog/domain/entities/learning_language.dart';
import 'package:study_lingo/features/study/domain/entities/study_topic.dart';
import 'package:study_lingo/features/study/domain/usecases/fetch_study_topics.dart';
import 'package:study_lingo/features/study/presentation/bloc/study_topics_cubit.dart';

class MockFetchStudyTopicsUseCase extends Mock
    implements FetchStudyTopicsUseCase {}

void main() {
  const english = LearningLanguage(
    code: 'en',
    labelEn: 'English',
    labelVi: 'Tiếng Anh',
    nativeName: 'English',
    iconKey: 'language',
  );
  const japanese = LearningLanguage(
    code: 'ja',
    labelEn: 'Japanese',
    labelVi: 'Tiếng Nhật',
    nativeName: '日本語',
    iconKey: 'vocabulary',
  );

  const topic = StudyTopic(
    id: 'en_daily',
    languageCode: 'en',
    title: 'Daily Conversation',
    subtitle: 'Hội thoại',
    emoji: '💬',
    lessonCount: 2,
  );

  late MockFetchStudyTopicsUseCase fetchTopics;

  setUpAll(() {
    registerFallbackValue(english);
  });

  setUp(() {
    fetchTopics = MockFetchStudyTopicsUseCase();
  });

  blocTest<StudyTopicsCubit, StudyTopicsState>(
    'load() emits [loading, success] with topics for the requested language',
    setUp: () {
      when(() => fetchTopics(any())).thenAnswer(
        (_) async => const Right<Failure, List<StudyTopic>>([topic]),
      );
    },
    build: () => StudyTopicsCubit(fetchTopics),
    act: (cubit) => cubit.load(english),
    expect: () => [
      const StudyTopicsState(
        status: StudyTopicsStatus.loading,
        language: english,
      ),
      const StudyTopicsState(
        status: StudyTopicsStatus.success,
        language: english,
        topics: [topic],
      ),
    ],
  );

  blocTest<StudyTopicsCubit, StudyTopicsState>(
    'load() emits [loading, failure] when the use case returns a Failure',
    setUp: () {
      when(() => fetchTopics(any())).thenAnswer(
        (_) async => const Left<Failure, List<StudyTopic>>(UnknownFailure('x')),
      );
    },
    build: () => StudyTopicsCubit(fetchTopics),
    act: (cubit) => cubit.load(japanese),
    expect: () => [
      const StudyTopicsState(
        status: StudyTopicsStatus.loading,
        language: japanese,
      ),
      const StudyTopicsState(
        status: StudyTopicsStatus.failure,
        language: japanese,
      ),
    ],
  );
}
