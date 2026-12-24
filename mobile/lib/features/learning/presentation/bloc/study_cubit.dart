import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/unit.dart';
import '../../domain/repositories/study_repository.dart';
import 'sync_cubit.dart';

/// Loading while both are null.
class StudyState<T> extends Equatable {
  const StudyState({this.data, this.error});

  final T? data;
  final AuthException? error;

  @override
  List<Object?> get props => [data, error];
}

/// Loads one page of a language center. Finished lessons go out first, so the
/// progress shown includes them.
class StudyCubit<T> extends Cubit<StudyState<T>> {
  StudyCubit(
    this._repository,
    this._sync, {
    required this.lang,
    required this.path,
    required this.parse,
  }) : super(StudyState<T>());

  final StudyRepository _repository;
  final SyncCubit _sync;
  final String lang;
  final String path;
  final T Function(Json json) parse;

  Future<void> load() async {
    if (state.error != null) emit(StudyState(data: state.data));
    await _sync.flush();
    try {
      final data = parse(await _repository.fetch(lang, path));
      if (!isClosed) emit(StudyState(data: data));
    } on AuthException catch (e) {
      // Keep showing what was loaded before when only the network is gone.
      if (!isClosed && state.data == null) emit(StudyState(error: e));
    }
  }
}
