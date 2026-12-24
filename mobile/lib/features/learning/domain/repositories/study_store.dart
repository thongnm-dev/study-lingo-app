import '../entities/position.dart';

/// What studying keeps on this device, so a lost network loses nothing. Kept
/// per user and not cleared on sign-out: results may still wait to be sent.
abstract class StudyStore {
  Future<Draft?> draft(String user, String unitId);
  Future<void> saveDraft(String user, String unitId, Draft draft);
  Future<void> clearDraft(String user, String unitId);

  /// Finished lessons and reviews not sent yet, oldest first.
  Future<List<Outgoing>> outbox(String user);
  Future<void> enqueue(String user, Outgoing outgoing);
  Future<void> dequeue(String user, Set<String> ids);

  /// Reading aids of a language, such as furigana. On unless turned off.
  Future<bool> aid(String name);
  Future<void> setAid(String name, bool on);
}
