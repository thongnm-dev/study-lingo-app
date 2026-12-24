import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/position.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/unit.dart';
import '../../domain/repositories/study_repository.dart';
import '../../domain/repositories/study_store.dart';
import '../../domain/services/grade.dart';
import 'sync_cubit.dart';

enum Saving { sending, saved, waiting }

class PlayerState extends Equatable {
  const PlayerState({
    required this.position,
    this.resumed = false,
    this.score,
    this.saving = Saving.sending,
    this.roadmap,
  });

  final Position position;

  /// Whether this step is where the learner stopped last time.
  final bool resumed;

  /// Set at the end of the lesson.
  final Score? score;
  final Saving saving;

  /// The path after a passed lesson, for what comes next.
  final Roadmap? roadmap;

  @override
  List<Object?> get props => [position, resumed, score, saving, roadmap];
}

/// Picks the newer place between this device and the server. A place older than
/// the last finished run is dropped.
Draft? resumeFrom(Draft? local, Lesson lesson) {
  final saved = lesson.saved;
  final newest = local == null || saved == null
      ? local ?? saved
      : saved.savedAt.isAfter(local.savedAt)
      ? saved
      : local;
  final finished = lesson.finishedAt;
  return newest != null && finished != null && !newest.savedAt.isAfter(finished)
      ? null
      : newest;
}

/// Walks through a lesson: intro, cards, exercises, test, result. Every step
/// is saved on the device first and then sent.
class PlayerCubit extends Cubit<PlayerState> {
  PlayerCubit(
    this._repository,
    this._store,
    this._sync, {
    required this.user,
    required this.lang,
    required this.lesson,
    required List<String> cards,
    required this.parseRoadmap,
    Draft? local,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       steps = _stepsOf(lesson, cards),
       super(
         _start(
           resumeFrom(local, lesson),
           _stepsOf(lesson, cards),
           (now ?? DateTime.now)().toUtc(),
         ),
       ) {
    _last = _now();
  }

  /// A phone put down for longer doesn't count as studying.
  static const _maxGap = Duration(minutes: 2);

  final StudyRepository _repository;
  final StudyStore _store;
  final SyncCubit _sync;
  final String user;
  final String lang;
  final Lesson lesson;
  final Roadmap Function(Json json) parseRoadmap;
  final DateTime Function() _now;
  final List<String> steps;
  late DateTime _last;

  int get index => steps.indexOf(state.position.step);

  static List<String> _stepsOf(Lesson lesson, List<String> cards) {
    final quiz = lesson.questions.where((q) => !q.practice).firstOrNull;
    return [
      Position.intro,
      ...cards,
      for (final q in lesson.questions) ...[
        if (identical(q, quiz)) Position.quiz,
        q.id,
      ],
    ];
  }

  static PlayerState _start(Draft? draft, List<String> steps, DateTime now) {
    final position = draft?.position;
    if (position == null) {
      return PlayerState(
        position: Position(step: Position.intro, startedAt: now),
      );
    }
    // The lesson changed and the step is gone: start over, with the answers.
    if (!steps.contains(position.step)) {
      return PlayerState(position: position.copyWith(step: Position.intro));
    }
    return PlayerState(
      position: position,
      resumed: position.step != Position.intro,
    );
  }

  Future<void> answer(Question question, Answer given) => _moveTo(
    state.position.copyWith(
      answers: {
        ...state.position.answers,
        question.id: Given(given, _now().toUtc()),
      },
    ),
  );

  Future<void> next() async {
    if (index + 1 < steps.length) {
      return _moveTo(state.position.copyWith(step: steps[index + 1]));
    }
    final done = _timed(state.position);
    emit(
      PlayerState(
        position: done,
        score: Score.of(lesson.questions, done.answers, lesson.passRatio),
      ),
    );
    final known = {for (final q in lesson.questions) q.id};
    await _sync.add(
      Outgoing(lang, {
        'id': const Uuid().v4(),
        'unitId': lesson.id,
        'startedAt': done.startedAt.toIso8601String(),
        'completedAt': _now().toUtc().toIso8601String(),
        'activeSeconds': done.activeSeconds,
        'answers': [
          for (final e in done.answers.entries)
            if (known.contains(e.key))
              {
                'questionVersionId': e.key,
                'answer': e.value.answer,
                'answeredAt': e.value.at.toIso8601String(),
              },
        ],
      }),
    );
    await _store.clearDraft(user, lesson.id);
    await send();
  }

  /// Sends the result, and finds out what comes next.
  Future<void> send() async {
    await _sync.flush();
    if (isClosed || state.score == null) return;
    if (_sync.state.waiting > 0) return _emitResult(Saving.waiting);
    _emitResult(Saving.saved);
    if (!state.score!.passed) return;
    try {
      final roadmap = parseRoadmap(await _repository.fetch(lang, '/roadmap'));
      if (!isClosed && state.score != null) {
        _emitResult(Saving.saved, roadmap);
      }
    } on AuthException {
      // The way back to the path is still there.
    }
  }

  /// Takes the test again.
  void retry() {
    final now = _last = _now();
    emit(
      PlayerState(
        position: Position(step: Position.quiz, startedAt: now.toUtc()),
      ),
    );
  }

  void _emitResult(Saving saving, [Roadmap? roadmap]) => emit(
    PlayerState(
      position: state.position,
      score: state.score,
      saving: saving,
      roadmap: roadmap,
    ),
  );

  Future<void> _moveTo(Position next) async {
    final position = _timed(next);
    emit(PlayerState(position: position));
    final draft = Draft(position: position, savedAt: _now().toUtc());
    await _store.saveDraft(user, lesson.id, draft);
    try {
      await _repository.savePosition(lang, lesson.id, draft);
    } on AuthException {
      // The device has it, and the next step sends a newer one.
    }
  }

  Position _timed(Position position) {
    final now = _now();
    final gap = now.difference(_last);
    _last = now;
    return position.copyWith(
      activeSeconds:
          position.activeSeconds +
          ((gap > _maxGap ? _maxGap : gap).inMilliseconds / 1000).round(),
    );
  }
}
