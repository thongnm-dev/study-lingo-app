import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/position.dart';
import '../domain/entities/unit.dart';
import '../domain/repositories/study_store.dart';

/// [StudyStore] in the settings storage of the phone. It answers from memory
/// once open, so reading and then writing the queue can't be interleaved.
class PrefsStudyStore implements StudyStore {
  const PrefsStudyStore();

  static Future<SharedPreferences> get _prefs =>
      SharedPreferences.getInstance();

  static String _draftKey(String user, String unitId) => 'lesson.$user.$unitId';
  static String _outboxKey(String user) => 'outbox.$user';

  @override
  Future<Draft?> draft(String user, String unitId) async {
    final saved = (await _prefs).getString(_draftKey(user, unitId));
    return saved == null ? null : Draft.fromJson(jsonDecode(saved) as Json);
  }

  @override
  Future<void> saveDraft(String user, String unitId, Draft draft) async =>
      (await _prefs).setString(_draftKey(user, unitId), jsonEncode(draft));

  @override
  Future<void> clearDraft(String user, String unitId) async =>
      (await _prefs).remove(_draftKey(user, unitId));

  @override
  Future<List<Outgoing>> outbox(String user) async => _read(await _prefs, user);

  @override
  Future<void> enqueue(String user, Outgoing outgoing) async {
    final prefs = await _prefs;
    await _write(prefs, user, [..._read(prefs, user), outgoing]);
  }

  @override
  Future<void> dequeue(String user, Set<String> ids) async {
    final prefs = await _prefs;
    await _write(prefs, user, [
      for (final o in _read(prefs, user))
        if (!ids.contains(o.id)) o,
    ]);
  }

  @override
  Future<bool> aid(String name) async =>
      (await _prefs).getBool('aid.$name') ?? true;

  @override
  Future<void> setAid(String name, bool on) async =>
      (await _prefs).setBool('aid.$name', on);

  static List<Outgoing> _read(SharedPreferences prefs, String user) => [
    for (final o in prefs.getStringList(_outboxKey(user)) ?? const <String>[])
      Outgoing.fromJson(jsonDecode(o) as Json),
  ];

  static Future<void> _write(
    SharedPreferences prefs,
    String user,
    List<Outgoing> outbox,
  ) => prefs.setStringList(_outboxKey(user), [
    for (final o in outbox) jsonEncode(o),
  ]);
}
