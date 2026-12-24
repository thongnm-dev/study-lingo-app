import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../learning/domain/entities/position.dart';
import '../../../../learning/presentation/bloc/review_cubit.dart' show Rating;
import '../../../../learning/presentation/bloc/sync_cubit.dart';
import '../../domain/entities/character.dart';

class ScriptReviewState extends Equatable {
  const ScriptReviewState({
    this.index = 0,
    this.chosen,
    this.rated = 0,
    this.remembered = 0,
    this.waiting = false,
  });

  final int index;

  /// The reading picked for this card.
  final String? chosen;

  /// Cards answered so far. Skipped ones stay due.
  final int rated;
  final int remembered;

  /// Whether results are only on this device after the last card.
  final bool waiting;

  @override
  List<Object?> get props => [index, chosen, rated, remembered, waiting];
}

/// Goes through characters to read and to write. The rating follows from the
/// answer, so the learner doesn't rate.
class ScriptReviewCubit extends Cubit<ScriptReviewState> {
  ScriptReviewCubit(this._sync, this.cards, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const ScriptReviewState());

  final SyncCubit _sync;
  final List<ScriptCard> cards;
  final DateTime Function() _now;

  ScriptCard? get card => cards.elementAtOrNull(state.index);

  /// Picks a reading.
  Future<void> choose(String reading) async {
    if (state.chosen != null) return;
    await _rate(
      reading == card!.answer ? Rating.good : Rating.again,
      chosen: reading,
    );
  }

  /// The character was written, at the first or the second try.
  Future<void> wrote({
    required bool right,
    required bool first,
    required bool helped,
  }) => _rate(
    !right
        ? Rating.again
        : first && !helped
        ? Rating.good
        : Rating.hard,
    helped: helped,
  );

  Future<void> _rate(
    Rating rating, {
    String? chosen,
    bool helped = false,
  }) async {
    final id = card!.id;
    emit(
      ScriptReviewState(
        index: state.index,
        chosen: chosen,
        rated: state.rated + 1,
        remembered: state.remembered + (rating == Rating.again ? 0 : 1),
      ),
    );
    await _sync.add(
      Outgoing.review('ja', {
        'id': const Uuid().v4(),
        'cardId': id,
        'rating': rating.value,
        'reviewedAt': _now().toUtc().toIso8601String(),
        'usedHint': helped,
      }),
    );
  }

  Future<void> next() async {
    void show({bool waiting = false}) => emit(
      ScriptReviewState(
        index: waiting ? state.index : state.index + 1,
        rated: state.rated,
        remembered: state.remembered,
        waiting: waiting,
      ),
    );
    show();
    if (card != null) return;
    await _sync.flush();
    if (!isClosed && _sync.state.waiting > 0) show(waiting: true);
  }

  @override
  Future<void> close() {
    // Left in the middle: what was answered still counts.
    if (card != null) _sync.flush();
    return super.close();
  }
}
