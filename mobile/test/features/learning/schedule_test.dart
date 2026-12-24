import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/features/learning/domain/services/schedule.dart';

void main() {
  test('counts days by the calendar', () {
    final now = DateTime(2026, 12, 24, 21);
    expect(
      [
        for (final at in [
          DateTime(2026, 12, 20),
          DateTime(2026, 12, 24, 23),
          DateTime(2026, 12, 25, 1),
          DateTime(2027, 1, 3),
        ])
          daysUntil(at, now: now),
      ],
      [0, 0, 1, 10],
    );
  });

  test('searches without accents', () {
    expect(searchable(' Đại học Xué '), 'dai hoc xue');
    expect(searchable('がくせい'), 'かくせい');
  });
}
