import 'package:unorm_dart/unorm_dart.dart' as unorm;

final _marks = RegExp(r'\p{Mn}', unicode: true);

/// Days from today to [at] by the calendar, not by the hour. 0 when overdue.
int daysUntil(DateTime at, {DateTime? now}) {
  // Whole days in UTC, so that a clock change doesn't cost a day.
  int day(DateTime t) =>
      DateTime.utc(t.year, t.month, t.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  final days = day(at.toLocal()) - day(now ?? DateTime.now());
  return days < 0 ? 0 : days;
}

/// Drops case and accents by the rules that made the search text on the server.
String searchable(String text) => unorm
    .nfd(text.toLowerCase())
    .replaceAll(_marks, '')
    .replaceAll('đ', 'd')
    .trim();
