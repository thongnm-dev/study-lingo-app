import 'package:equatable/equatable.dart';

enum StudyReason { travel, work, exam, hobby }

/// A language the user studies, with the goal set for it.
class Enrollment extends Equatable {
  const Enrollment({
    required this.lang,
    required this.level,
    required this.dailyMinutes,
    this.reason,
    this.knowsKana = false,
    this.hidden = false,
  });

  final String lang;
  final String level;
  final int dailyMinutes;
  final StudyReason? reason;

  /// Japanese only: the user can skip the Kana stage.
  final bool knowsKana;

  /// Hidden from the overview. The goal and progress are kept.
  final bool hidden;

  @override
  List<Object?> get props => [
    lang,
    level,
    dailyMinutes,
    reason,
    knowsKana,
    hidden,
  ];
}
