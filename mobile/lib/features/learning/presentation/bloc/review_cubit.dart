import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/position.dart';
import 'player_cubit.dart' show Saving;
import 'sync_cubit.dart';

/// How well the learner remembered, in the numbers of the API.
enum Rating {
  again(1),
  hard(2),
  good(3),
  easy(4);

  const Rating(this.value);

  final int value;
}

class ReviewSession extends Equatable {
  const ReviewSession({
    required this.queue,
    this.index = 0,
    this.open = false,
    this.hints = 0,
    this.remembered = 0,
    this.saving = Saving.sending,
  });

  /// Card ids in the order they are asked. Forgotten ones come a second time.
  final List<({String id, bool repeat})> queue;
  final int index;

  /// Whether the back of the card is showing.
  final bool open;

  /// How many hints were opened on this card.
  final int hints;

  /// Cards remembered at the first try.
  final int remembered;

  /// Counts once the session is [done].
  final Saving saving;

  bool get done => index >= queue.length;

  @override
  List<Object?> get props => [queue, index, open, hints, remembered, saving];
}

/// Goes through the due cards. Every rating is kept on the device at once and
/// all are sent together when the session ends or the learner leaves.
class ReviewCubit extends Cubit<ReviewSession> {
  ReviewCubit(
    this._sync, {
    required this.lang,
    required List<String> cards,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(
         ReviewSession(
           queue: [for (final id in cards) (id: id, repeat: false)],
         ),
       );

  final SyncCubit _sync;
  final String lang;
  final DateTime Function() _now;

  void reveal() => emit(
    ReviewSession(
      queue: state.queue,
      index: state.index,
      open: true,
      hints: state.hints,
      remembered: state.remembered,
    ),
  );

  void hint() => emit(
    ReviewSession(
      queue: state.queue,
      index: state.index,
      hints: state.hints + 1,
      remembered: state.remembered,
    ),
  );

  /// With a hint the card was not really remembered.
  bool allows(Rating rating) =>
      state.hints == 0 || rating.value <= Rating.hard.value;

  Future<void> rate(Rating rating) async {
    final ReviewSession(:queue, :index, :hints, :remembered) = state;
    final (:id, :repeat) = queue[index];
    final forgot = rating == Rating.again;
    emit(
      ReviewSession(
        queue: [...queue, if (forgot) (id: id, repeat: true)],
        index: index + 1,
        remembered: remembered + (repeat || forgot ? 0 : 1),
      ),
    );
    // Asking again only helps memory. It doesn't change the schedule.
    if (!repeat) {
      await _sync.add(
        Outgoing.review(lang, {
          'id': const Uuid().v4(),
          'cardId': id,
          'rating': rating.value,
          'reviewedAt': _now().toUtc().toIso8601String(),
          'usedHint': hints > 0,
        }),
      );
    }
    if (!isClosed && state.done) await send();
  }

  /// Sends the results, at the end or when the network is back.
  Future<void> send() async {
    await _sync.flush();
    if (isClosed) return;
    emit(
      ReviewSession(
        queue: state.queue,
        index: state.index,
        remembered: state.remembered,
        saving: _sync.state.waiting > 0 ? Saving.waiting : Saving.saved,
      ),
    );
  }

  @override
  Future<void> close() {
    // Left in the middle: what was rated still counts.
    if (!state.done) _sync.flush();
    return super.close();
  }
}
