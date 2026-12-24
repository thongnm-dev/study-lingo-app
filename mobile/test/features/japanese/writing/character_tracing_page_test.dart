import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/core/stroke/stroke_templates.dart';
import 'package:study_lingo/features/japanese/writing/domain/entities/japanese_script.dart';
import 'package:study_lingo/features/japanese/writing/presentation/pages/character_tracing_page.dart';

import '../../../helpers/draw.dart';
import '../../../helpers/test_di.dart';
import '../../../helpers/test_router.dart';

void main() {
  final a = parseStrokeTemplates(
    File('assets/strokes/ja/trial.json').readAsStringSync(),
  )['あ']!;

  setUp(useTestServiceLocator);

  Future<void> open(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        materialAppRouter(
          router: buildTestRouter(
            home: const CharacterTracingPage(script: JapaneseScript.hiragana),
          ),
        ),
      );
      // The stroke file is a real asset read.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('accepts a kana written like the model', (tester) async {
    await open(tester);
    await drawStrokes(tester, a);
    await tester.tap(find.text('Kiểm tra'));
    await tester.pump();

    expect(find.text('Viết đúng rồi'), findsOneWidget);
  });

  testWidgets('says which stroke is missing', (tester) async {
    await open(tester);
    await drawStrokes(tester, a.sublist(0, 2));
    await tester.tap(find.text('Kiểm tra'));
    await tester.pump();

    expect(find.text('Còn thiếu nét số 3'), findsOneWidget);
  });

  testWidgets('says when a character without stroke data can not be checked', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Tiếp')); // い has no trial data
    await tester.pumpAndSettle();

    expect(find.text('Kiểm tra'), findsNothing);
    expect(find.textContaining('chưa có chấm nét'), findsOneWidget);
  });
}
