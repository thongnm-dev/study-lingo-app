import 'dart:convert';
import 'dart:math';

import 'geometry.dart';

/// Model strokes keyed by character.
typedef StrokeTemplates = Map<String, List<Stroke>>;

/// Reads a stroke file: `{"chars": {"人": [[[x, y], ...], ...]}}`, coordinates
/// from 0 to 1.
StrokeTemplates parseStrokeTemplates(String source) => strokeTemplates(
  (jsonDecode(source) as Map<String, dynamic>)['chars'] as Map<String, dynamic>,
);

/// Reads what is under `chars` in a stroke file.
StrokeTemplates strokeTemplates(Map<String, dynamic> chars) => chars.map(
  (char, strokes) => MapEntry(char, [
    for (final stroke in strokes as List)
      [
        for (final p in stroke as List)
          Point(((p as List)[0] as num).toDouble(), (p[1] as num).toDouble()),
      ],
  ]),
);
