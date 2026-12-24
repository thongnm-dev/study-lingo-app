import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_lingo/core/session/current_user.dart';
import 'package:study_lingo/features/english/study/english_study.dart';
import 'package:study_lingo/features/learning/data/prefs_study_store.dart';
import 'package:study_lingo/features/learning/domain/entities/lesson.dart';
import 'package:study_lingo/features/learning/domain/entities/position.dart';
import 'package:study_lingo/features/learning/presentation/bloc/player_cubit.dart';
import 'package:study_lingo/features/learning/presentation/bloc/sync_cubit.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_study.dart';

void main() {
  const store = PrefsStudyStore();
  final user = FakeAuthRepository.user.id;
  late FakeStudyRepository server;
  late SyncCubit sync;
  late Lesson lesson;
  var now = DateTime.utc(2026, 12, 24, 8);

  PlayerCubit play({Draft? local}) {
    final cubit = PlayerCubit(
      server,
      store,
      sync,
      user: user,
      lang: 'en',
      lesson: lesson,
      cards: ['v1'],
      parseRoadmap: EnglishRoadmap.fromJson,
      local: local,
      now: () => now,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  Future<void> through(PlayerCubit cubit, String until) async {
    while (cubit.state.position.step != until) {
      await cubit.next();
    }
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    now = DateTime.utc(2026, 12, 24, 8);
    server = FakeStudyRepository();
    sync = SyncCubit(
      server,
      store,
      CurrentUser()..value = FakeAuthRepository.user,
    );
    addTearDown(sync.close);
    lesson = EnglishLesson.fromJson(await server.fetch('en', '/units/en-1'));
  });

  test('puts the test cover before the first question that counts', () {
    expect(play().steps, ['intro', 'v1', 'p1', 'p2', 'quiz', 'q1', 'q2']);
  });

  test('finishing sends one attempt and finds the next lesson', () async {
    final cubit = play();
    await through(cubit, 'q1');
    await cubit.answer(lesson.questions[2], {'text': 'am'});
    await cubit.next();
    await cubit.answer(lesson.questions[3], {
      'order': ["I'm", 'a', 'student'],
    });
    await cubit.next();

    final attempt = server.sent.single.attempt!;
    expect(attempt['unitId'], 'en-1');
    expect(
      [
        for (final a in attempt['answers'] as List)
          (a as Map)['questionVersionId'],
      ],
      ['q1', 'q2'],
    );
    expect(cubit.state.score!.passed, isTrue);
    expect(cubit.state.saving, Saving.saved);
    expect(cubit.state.roadmap, isNotNull);
    expect(await store.draft(user, 'en-1'), isNull);
  });

  test('offline keeps the result on the device until it can be sent', () async {
    server.status = 0;
    final cubit = play();
    await through(cubit, 'q2');
    await cubit.next();
    expect(cubit.state.saving, Saving.waiting);
    expect(await store.outbox(user), hasLength(1));

    server.status = null;
    await cubit.send();
    expect(cubit.state.saving, Saving.saved);
    expect(server.sent, hasLength(1));
  });

  test('comes back to the same step with the answers', () async {
    final first = play();
    await through(first, 'q1');
    await first.answer(lesson.questions[2], {'text': 'am'});

    final again = play(local: await store.draft(user, 'en-1'));
    expect(again.state.resumed, isTrue);
    expect(again.state.position, first.state.position);
  });

  test('counts at most two minutes for a phone put down', () async {
    final cubit = play();
    now = now.add(const Duration(seconds: 30));
    await cubit.next();
    now = now.add(const Duration(hours: 1));
    await cubit.next();
    expect(cubit.state.position.activeSeconds, 150);
  });

  test('taking the test again starts a new attempt', () async {
    final cubit = play();
    await through(cubit, 'q2');
    await cubit.next();
    expect(cubit.state.score!.passed, isFalse);
    cubit.retry();
    expect(cubit.state.position.step, Position.quiz);
    expect(cubit.state.position.answers, isEmpty);
    await through(cubit, 'q2');
    await cubit.next();
    expect({for (final o in server.sent) o.id}, hasLength(2));
  });

  group('resumeFrom', () {
    Draft at(int minute) => Draft(
      position: Position(step: 'v1', startedAt: now),
      savedAt: now.add(Duration(minutes: minute)),
    );
    Lesson saved({Draft? draft, DateTime? finished}) => EnglishLesson.fromJson({
      'id': 'en-1',
      'introVi': '',
      'minutes': 1,
      'draft': false,
      'state': 'open',
      ...englishLesson,
      if (draft != null) ...draft.toJson(),
      'finishedAt': finished?.toIso8601String(),
    });

    test('takes the newer of the device and the server', () {
      expect(resumeFrom(at(1), saved(draft: at(2))), at(2));
      expect(resumeFrom(at(3), saved(draft: at(2))), at(3));
      expect(resumeFrom(null, saved()), isNull);
    });

    test('drops a place from before the last finished run', () {
      final finished = now.add(const Duration(minutes: 2));
      expect(resumeFrom(at(1), saved(finished: finished)), isNull);
      expect(resumeFrom(at(3), saved(finished: finished)), at(3));
    });
  });
}
