import '../entities/position.dart';
import '../entities/unit.dart';

/// Lessons and progress on the server. Every call throws an `AuthException`
/// with a message to show when it fails.
abstract class StudyRepository {
  /// Reads [path] of a language center, for example `/roadmap`.
  Future<Json> fetch(String lang, String path);

  Future<void> savePosition(String lang, String unitId, Draft draft);

  Future<void> sendAttempt(Outgoing outgoing);
}
