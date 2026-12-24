import 'dart:convert';
import 'dart:math';

import 'geometry.dart';

/// Model strokes keyed by character.
typedef StrokeTemplates = Map<String, List<Stroke>>;

/// Reads a stroke file: `{"chars": {"人": [[[x, y], ...], ...]}}`, coordinates
/// from 0 to 1.
StrokeTemplates parseStrokeTemplates(String source) {
  final chars = (jsonDecode(source) as Map<String, dynamic>)['chars'];
  return (chars as Map<String, dynamic>).map(
    (char, strokes) => MapEntry(char, [
      for (final stroke in strokes as List)
        [
          for (final p in stroke as List)
            Point(((p as List)[0] as num).toDouble(), (p[1] as num).toDouble()),
        ],
    ]),
  );
}
