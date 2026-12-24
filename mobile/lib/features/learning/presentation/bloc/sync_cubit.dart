import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/session/current_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/position.dart';
import '../../domain/repositories/study_repository.dart';
import '../../domain/repositories/study_store.dart';

class SyncState extends Equatable {
  const SyncState({this.waiting = 0, this.revision = 0});

  /// Finished lessons and reviews that are only on this device so far.
  final int waiting;

  /// Goes up when progress changed, so open pages know to load again.
  final int revision;

  @override
  List<Object?> get props => [waiting, revision];
}

/// Sends finished lessons and reviews in the order they were done, now or when
/// the network is back. Shared by the whole app.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit(this._repository, this._store, this._user)
    : super(const SyncState());

  static const _retryAfter = Duration(seconds: 30);

  /// How many reviews go out in one request.
  static const _maxBatch = 50;

  final StudyRepository _repository;
  final StudyStore _store;
  final CurrentUser _user;
  Future<void>? _running;
  Timer? _retry;

  /// Keeps a result on the device. [flush] sends it.
  Future<void> add(Outgoing outgoing) async {
    if (_user.value case final user?) await _store.enqueue(user.id, outgoing);
  }

  /// Sends what is waiting. Calls made while it runs wait for the same run.
  Future<void> flush() =>
      _running ??= _flush().whenComplete(() => _running = null);

  /// Tells open pages that progress changed.
  void changed() =>
      emit(SyncState(waiting: state.waiting, revision: state.revision + 1));

  Future<void> _flush() async {
    _retry?.cancel();
    final user = _user.value;
    if (user == null) return;
    var sent = false;
    final skipped = <String>{};
    // Reads the queue again each time: a lesson may finish while this runs.
    while (true) {
      final waiting = (await _store.outbox(
        user.id,
      )).where((o) => !skipped.contains(o.id));
      final first = waiting.firstOrNull;
      if (first == null) break;
      final reviews = waiting
          .takeWhile((o) => o.review != null && o.lang == first.lang)
          .take(_maxBatch)
          .toList();
      final ids = {first.id, for (final o in reviews) o.id};
      try {
        if (first.attempt case final attempt?) {
          await _repository.sendAttempt(first.lang, attempt);
        } else if (first.handwriting case final handwriting?) {
          await _repository.post(first.lang, '/handwriting', handwriting);
        } else {
          await _repository.sendReviews(first.lang, [
            for (final o in reviews) o.review!,
          ]);
        }
      } on AuthException catch (e) {
        // The language is hidden now. It must not hold up the others.
        if (e.status == 403) {
          skipped.addAll(ids);
          continue;
        }
        // The server would refuse these forever: the lesson is gone, or the
        // answers no longer fit it.
        if (!const {400, 404, 409}.contains(e.status)) break;
      }
      await _store.dequeue(user.id, ids);
      sent = true;
    }
    final waiting = (await _store.outbox(user.id)).length;
    if (isClosed) return;
    emit(
      SyncState(
        waiting: waiting,
        revision: sent ? state.revision + 1 : state.revision,
      ),
    );
    if (waiting > 0) _retry = Timer(_retryAfter, flush);
  }

  @override
  Future<void> close() {
    _retry?.cancel();
    return super.close();
  }
}
