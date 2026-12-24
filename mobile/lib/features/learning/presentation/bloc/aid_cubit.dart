import 'package:bloc/bloc.dart';

import '../../domain/repositories/study_store.dart';

/// A reading aid the learner can turn off, remembered on this device.
class AidCubit extends Cubit<bool> {
  AidCubit(this._store, this._name) : super(true);

  final StudyStore _store;
  final String _name;

  Future<void> load() async {
    final on = await _store.aid(_name);
    if (!isClosed) emit(on);
  }

  Future<void> toggle() {
    emit(!state);
    return _store.setAid(_name, state);
  }
}
