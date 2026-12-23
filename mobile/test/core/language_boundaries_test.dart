import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Each language keeps its own learning structure, so their folders must not
/// import each other. Shared code goes to `core/`.
void main() {
  const languages = ['english', 'japanese', 'chinese'];

  test('language features do not import each other', () {
    for (final own in languages) {
      final files = Directory('lib/features/$own')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));
      expect(files, isNotEmpty);
      for (final file in files) {
        final imports = file.readAsLinesSync().where(
          (l) => l.startsWith('import ') || l.startsWith('export '),
        );
        for (final other in languages.where((l) => l != own)) {
          expect(
            imports.where((l) => l.contains('/$other/')),
            isEmpty,
            reason: '${file.path} imports $other',
          );
        }
      }
    }
  });
}
