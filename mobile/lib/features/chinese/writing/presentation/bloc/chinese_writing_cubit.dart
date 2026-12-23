import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/chinese_character.dart';
import '../../domain/repositories/chinese_writing_repository.dart';

class ChineseWritingState extends Equatable {
  const ChineseWritingState({this.characters = const [], this.index = 0});

  final List<ChineseCharacter> characters;
  final int index;

  ChineseCharacter? get current =>
      characters.isEmpty ? null : characters[index];
  bool get isLast => index >= characters.length - 1;

  @override
  List<Object?> get props => [characters, index];
}

/// Walks through the practice characters.
class ChineseWritingCubit extends Cubit<ChineseWritingState> {
  ChineseWritingCubit(this._repository) : super(const ChineseWritingState());

  final ChineseWritingRepository _repository;

  Future<void> load() async {
    final characters = await _repository.fetchCharacters();
    if (!isClosed) emit(ChineseWritingState(characters: characters));
  }

  void next() {
    if (state.isLast) return;
    emit(
      ChineseWritingState(characters: state.characters, index: state.index + 1),
    );
  }
}
