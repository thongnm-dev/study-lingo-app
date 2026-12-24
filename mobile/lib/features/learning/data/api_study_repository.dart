import '../../account/data/session_api.dart';
import '../domain/entities/position.dart';
import '../domain/entities/unit.dart';
import '../domain/repositories/study_repository.dart';

/// [StudyRepository] backed by the LangLoop API.
class ApiStudyRepository implements StudyRepository {
  const ApiStudyRepository(this._api);

  final SessionApi _api;

  @override
  Future<Json> fetch(String lang, String path) =>
      _api.send('GET', '/v1/$lang$path');

  @override
  Future<void> savePosition(String lang, String unitId, Draft draft) => _api
      .send('PUT', '/v1/$lang/units/$unitId/position', data: draft.toJson());

  @override
  Future<void> sendAttempt(String lang, Json attempt) =>
      _api.send('POST', '/v1/$lang/attempts', data: attempt);

  @override
  Future<void> sendReviews(String lang, List<Json> reviews) =>
      _api.send('POST', '/v1/$lang/reviews', data: {'reviews': reviews});

  @override
  Future<Json> post(String lang, String path, Json body) =>
      _api.send('POST', '/v1/$lang$path', data: body);

  @override
  Future<void> saveItem(String lang, String itemId) =>
      _api.send('POST', '/v1/$lang/saved-items', data: {'itemId': itemId});
}
