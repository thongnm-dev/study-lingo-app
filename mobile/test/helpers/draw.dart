import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/core/stroke/geometry.dart';
import 'package:study_lingo/core/widgets/ink_canvas.dart';

/// Draws [strokes] (points from 0 to 1) on the page's canvas with a finger.
Future<void> drawStrokes(WidgetTester tester, List<Stroke> strokes) async {
  final box = tester.getRect(find.byType(InkCanvas));
  Offset at(Point<double> p) =>
      box.topLeft + Offset(p.x * box.width, p.y * box.height);
  for (final stroke in strokes) {
    final finger = await tester.startGesture(at(stroke.first));
    for (final p in stroke.skip(1)) {
      await finger.moveTo(at(p));
    }
    await finger.up();
  }
  await tester.pump();
}
