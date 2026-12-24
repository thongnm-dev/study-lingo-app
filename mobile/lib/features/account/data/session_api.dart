import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/session/session_keys.dart';
import '../../auth/data/repositories/api_guard.dart';

/// Calls the API as the signed-in user.
class SessionApi {
  const SessionApi(this._dio, this._storage, {required this.onSessionExpired});

  final Dio _dio;
  final FlutterSecureStorage _storage;

  /// Called when the server no longer accepts the session.
  final void Function() onSessionExpired;

  /// Keeps the answer in secure storage when [cacheKey] is given.
  Future<Map<String, dynamic>> send(
    String method,
    String path, {
    Map<String, dynamic>? data,
    String? cacheKey,
  }) => guardApi(() async {
    final token = await _storage.read(key: SessionKeys.token);
    try {
      final res = await _dio.request<dynamic>(
        path,
        data: data,
        options: Options(
          method: method,
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      final body = switch (res.data) {
        final Map<String, dynamic> json => json,
        _ => const <String, dynamic>{},
      };
      // The user may have signed out while this request was running.
      if (cacheKey != null &&
          await _storage.read(key: SessionKeys.token) == token) {
        await _storage.write(key: cacheKey, value: jsonEncode(body));
      }
      return body;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) onSessionExpired();
      rethrow;
    }
  });
}
