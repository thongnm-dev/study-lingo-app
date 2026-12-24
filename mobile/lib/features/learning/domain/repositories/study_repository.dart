import '../entities/position.dart';
import '../entities/unit.dart';

/// Lessons and progress on the server. Every call throws an `AuthException`
/// with a message to show when it fails.
abstract class StudyRepository {
  /// Reads [path] of a language center, for example `/roadmap`.
  Future<Json> fetch(String lang, String path);

  Future<void> savePosition(String lang, String unitId, Draft draft);

  /// Sends a finished lesson.
  Future<void> sendAttempt(String lang, Json attempt);

  Future<void> sendReviews(String lang, List<Json> reviews);

  /// Puts a word or a grammar point in the review schedule, due today.
  Future<void> saveItem(String lang, String itemId);
}
