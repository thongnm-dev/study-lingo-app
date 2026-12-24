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

  /// Finished lessons that are only on this device so far.
  final int waiting;

  /// Goes up when progress changed, so open pages know to load again.
  final int revision;

  @override
  List<Object?> get props => [waiting, revision];
}

/// Sends finished lessons in the order they were done, now or when the network
/// is back. Shared by the whole app.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit(this._repository, this._store, this._user)
    : super(const SyncState());

  static const _retryAfter = Duration(seconds: 30);

  final StudyRepository _repository;
  final StudyStore _store;
  final CurrentUser _user;
  Future<void>? _running;
  Timer? _retry;

  /// Keeps a finished lesson on the device. [flush] sends it.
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
      final outgoing = (await _store.outbox(
        user.id,
      )).where((o) => !skipped.contains(o.id)).firstOrNull;
      if (outgoing == null) break;
      try {
        await _repository.sendAttempt(outgoing);
      } on AuthException catch (e) {
        // The language is hidden now. It must not hold up the others.
        if (e.status == 403) {
          skipped.add(outgoing.id);
          continue;
        }
        // The server would refuse these forever: the lesson is gone, or the
        // answers no longer fit it.
        if (!const {400, 404, 409}.contains(e.status)) break;
      }
      await _store.dequeue(user.id, outgoing.id);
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
