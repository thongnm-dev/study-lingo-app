import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/library.dart';
import '../../domain/services/schedule.dart';

extension ReviewWords on AppLocalizations {
  /// How long until a card comes back, short enough for a button.
  String interval(int days) => switch (days) {
    < 30 => intervalDays(days),
    < 365 => intervalMonths((days / 30).round()),
    _ => intervalYears((days / 365).round()),
  };

  String when(DateTime at) => switch (daysUntil(at)) {
    0 => whenToday,
    1 => whenTomorrow,
    final days => whenLater(interval(days)),
  };

  String reviewState(ReviewState? review) => review == null
      ? studyStateOpen
      : libraryNote(switch (review.strength) {
          0 => strengthNew,
          1 => strengthLow,
          2 => strengthFair,
          3 => strengthGood,
          _ => strengthLong,
        }, when(review.dueAt));
}
