import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/stroke/writing_result.dart';
import '../../../../learning/domain/entities/position.dart';
import '../../../../learning/presentation/bloc/sync_cubit.dart';
import '../../domain/entities/character.dart';
import '../../domain/services/japanese_stroke_scorer.dart';
import 'character_cubit.dart';

class WritingSession extends Equatable {
  const WritingSession({
    required this.queue,
    this.index = 0,
    this.outcomes = const {},
  });

  final List<JapaneseCharacter> queue;
  final int index;

  /// By character, only for those that were tried.
  final Map<String, ({bool passed, int tries})> outcomes;

  bool get done => index >= queue.length;

  int get passed => outcomes.values.where((o) => o.passed).length;

  /// Characters not written right at the first try.
  List<JapaneseCharacter> get weak => [
    for (final c in queue)
      if (outcomes[c.symbol] case null || (passed: false, tries: _))
        c
      else if (outcomes[c.symbol]!.tries > 1)
        c,
  ];

  @override
  List<Object?> get props => [queue, index, outcomes];
}

/// Goes through the characters to practice and sends one result for each.
class WritingSessionCubit extends Cubit<WritingSession> {
  WritingSessionCubit(
    this._sync,
    List<JapaneseCharacter> characters, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(WritingSession(queue: characters));

  final SyncCubit _sync;
  final DateTime Function() _now;

  /// Keeps how the current character went. Only the first call for it counts.
  Future<void> record(CharacterState written, String strokeVersion) async {
    final character = state.queue[state.index];
    if (written.tries == 0 || state.outcomes.containsKey(character.symbol)) {
      return;
    }
    final passed = written.result?.accepted ?? false;
    emit(
      WritingSession(
        queue: state.queue,
        index: state.index,
        outcomes: {
          ...state.outcomes,
          character.symbol: (passed: passed, tries: written.tries),
        },
      ),
    );
    await _sync.add(
      Outgoing.handwriting('ja', {
        'id': const Uuid().v4(),
        'itemId': character.id,
        'passed': passed,
        'usedHint': written.helped,
        'tries': written.tries,
        'issues': [for (final kind in written.issues) _names[kind]!],
        'evaluatorVersion': japaneseScorerVersion,
        'strokeDataVersion': strokeVersion,
        'writtenAt': _now().toUtc().toIso8601String(),
      }),
    );
    await _sync.flush();
  }

  void next() => emit(
    WritingSession(
      queue: state.queue,
      index: state.index + 1,
      outcomes: state.outcomes,
    ),
  );

  void again() => emit(WritingSession(queue: state.weak));

  /// The names the web app and the server use.
  static const _names = {
    WritingIssueKind.missing: 'thieu-net',
    WritingIssueKind.extra: 'thua-net',
    WritingIssueKind.wrongOrder: 'sai-thu-tu',
    WritingIssueKind.reversed: 'sai-huong',
    WritingIssueKind.shape: 'chua-giong',
    WritingIssueKind.lookalike: 'giong-chu-khac',
    WritingIssueKind.offset: 'lech-vi-tri',
  };
}
