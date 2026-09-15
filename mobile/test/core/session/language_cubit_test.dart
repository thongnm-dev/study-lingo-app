import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/core/session/language_cubit.dart';
import 'package:study_lingo/features/catalog/domain/entities/learning_language.dart';

void main() {
  const japanese = LearningLanguage(
    code: 'ja',
    labelEn: 'Japanese',
    labelVi: 'Tiếng Nhật',
    nativeName: '日本語',
    iconKey: 'vocabulary',
  );

  group('LanguageCubit', () {
    test('starts with no language selected', () {
      expect(LanguageCubit().state, isNull);
    });

    blocTest<LanguageCubit, LearningLanguage?>(
      'select then reset returns to the picker',
      build: LanguageCubit.new,
      act: (cubit) => cubit
        ..select(japanese)
        ..reset(),
      expect: () => [japanese, null],
    );
  });
}
