import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/core/stroke/stroke_templates.dart';
import 'package:study_lingo/core/widgets/ink_canvas.dart';
import 'package:study_lingo/features/chinese/writing/presentation/pages/chinese_tracing_page.dart';

import '../../helpers/draw.dart';
import '../../helpers/test_di.dart';
import '../../helpers/test_router.dart';

void main() {
  final person = parseStrokeTemplates(
    File('assets/strokes/zh/trial.json').readAsStringSync(),
  )['人']!;

  setUp(useTestServiceLocator);

  Future<void> open(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        materialAppRouter(
          router: buildTestRouter(home: const ChineseTracingPage()),
        ),
      );
      // The stroke file is a real asset read.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('accepts a character written like the model', (tester) async {
    await open(tester);
    expect(find.text('rén'), findsOneWidget);

    await drawStrokes(tester, person);
    await tester.tap(find.text('Kiểm tra'));
    await tester.pump();

    expect(find.text('Viết đúng rồi'), findsOneWidget);
  });

  testWidgets('names the wrong strokes, then drops the verdict on redraw', (
    tester,
  ) async {
    await open(tester);
    await drawStrokes(tester, person.reversed.toList());
    await tester.tap(find.text('Kiểm tra'));
    await tester.pump();

    expect(find.text('Cần sửa một chút'), findsOneWidget);
    expect(find.text('Nét bạn viết thứ 1 phải là nét số 2'), findsOneWidget);

    await drawStrokes(tester, [person.first]);
    expect(find.text('Cần sửa một chút'), findsNothing);
  });

  testWidgets('ignores a second finger while writing', (tester) async {
    await open(tester);
    final box = tester.getRect(find.byType(InkCanvas));
    final finger = await tester.startGesture(box.center);
    final palm = await tester.startGesture(box.center + const Offset(0, 90));
    await palm.moveBy(const Offset(40, 0));
    await finger.moveBy(const Offset(30, 0));
    await palm.up();
    await finger.up();
    await tester.pump();

    final canvas = tester.widget<InkCanvas>(find.byType(InkCanvas));
    expect(canvas.strokes, hasLength(1));
    expect(canvas.strokes.single, hasLength(2));
  });

  testWidgets('next clears the canvas and moves on', (tester) async {
    await open(tester);
    await drawStrokes(tester, person);
    await tester.tap(find.text('Tiếp'));
    await tester.pumpAndSettle();

    expect(find.text('nǐ'), findsOneWidget);
    expect(tester.widget<InkCanvas>(find.byType(InkCanvas)).strokes, isEmpty);
    expect(
      tester
          .widget<ButtonStyleButton>(
            find.ancestor(
              of: find.text('Kiểm tra'),
              matching: find.bySubtype<ButtonStyleButton>(),
            ),
          )
          .onPressed,
      isNull,
    );
  });
}
