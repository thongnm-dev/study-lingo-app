import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/session/session_keys.dart';
import '../../../auth/data/repositories/api_guard.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/enrollment.dart';
import '../../domain/repositories/account_repository.dart';

/// [AccountRepository] backed by the LangLoop API.
class ApiAccountRepository implements AccountRepository {
  const ApiAccountRepository(
    this._dio,
    this._storage, {
    required this.onSessionExpired,
  });

  final Dio _dio;
  final FlutterSecureStorage _storage;

  /// Called when the server no longer accepts the session.
  final void Function() onSessionExpired;

  @override
  Future<(Account, List<Enrollment>)?> cached() async {
    final account = await _storage.read(key: SessionKeys.account);
    final enrollments = await _storage.read(key: SessionKeys.enrollments);
    if (account == null || enrollments == null) return null;
    return (
      _account(jsonDecode(account) as Map<String, dynamic>),
      _enrollments(jsonDecode(enrollments) as Map<String, dynamic>),
    );
  }

  @override
  Future<Account> account() async =>
      _account(await _send('GET', '/v1/me', cacheKey: SessionKeys.account));

  @override
  Future<Account> updateAccount({
    String? displayName,
    String? timezone,
    ThemeMode? theme,
    TextSize? textSize,
    bool? reduceMotion,
  }) async {
    final settings = {
      'theme': ?theme?.name,
      'textSize': ?textSize?.name,
      'reduceMotion': ?reduceMotion,
    };
    return _account(
      await _send(
        'PATCH',
        '/v1/me',
        data: {
          'displayName': ?displayName,
          'timezone': ?timezone,
          if (settings.isNotEmpty) 'settings': settings,
        },
        cacheKey: SessionKeys.account,
      ),
    );
  }

  @override
  Future<void> changePassword({
    required String current,
    required String next,
  }) => _send(
    'POST',
    '/v1/me/password',
    data: {'currentPassword': current, 'password': next},
  );

  @override
  Future<List<Device>> devices() async {
    final data = await _send('GET', '/v1/me/sessions');
    return [
      for (final json in _items(data))
        Device(
          id: json['id'] as String,
          platform: json['platform'] as String,
          current: json['current'] as bool,
          createdAt: DateTime.parse(json['createdAt'] as String),
          lastSeenAt: DateTime.parse(json['lastSeenAt'] as String),
        ),
    ];
  }

  @override
  Future<void> signOutDevice(String id) =>
      _send('DELETE', '/v1/me/sessions/$id');

  @override
  Future<List<Enrollment>> enrollments() async => _enrollments(
    await _send('GET', '/v1/enrollments', cacheKey: SessionKeys.enrollments),
  );

  @override
  Future<void> saveEnrollment(
    String lang, {
    StudyReason? reason,
    int? dailyMinutes,
    bool? knowsKana,
    bool? hidden,
  }) => _send(
    'PUT',
    '/v1/enrollments/$lang',
    data: {
      'reason': ?reason?.name,
      'dailyMinutes': ?dailyMinutes,
      'knowsKana': ?knowsKana,
      'hidden': ?hidden,
    },
  );

  @override
  Future<void> openCenter(String lang) =>
      _send('POST', '/v1/enrollments/$lang/open');

  @override
  Future<List<String>> levels(String lang) async {
    final data = await _send('GET', '/v1/languages');
    final language = _items(data).firstWhere((l) => l['lang'] == lang);
    return [
      for (final level in language['levels'] as List)
        (level as Map<String, dynamic>)['code'] as String,
    ];
  }

  Future<Map<String, dynamic>> _send(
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

  static Iterable<Map<String, dynamic>> _items(Map<String, dynamic> json) =>
      (json['items'] as List).cast<Map<String, dynamic>>();

  static Account _account(Map<String, dynamic> json) {
    final settings = json['settings'] as Map<String, dynamic>;
    return Account(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      timezone: json['timezone'] as String,
      settings: AccountSettings(
        theme: ThemeMode.values.byName(settings['theme'] as String),
        textSize: TextSize.values.byName(settings['textSize'] as String),
        reduceMotion: settings['reduceMotion'] as bool,
      ),
    );
  }

  static List<Enrollment> _enrollments(Map<String, dynamic> json) => [
    for (final e in _items(json))
      Enrollment(
        lang: e['lang'] as String,
        level: e['level'] as String,
        dailyMinutes: e['dailyMinutes'] as int,
        reason: switch (e['reason']) {
          final String name => StudyReason.values.byName(name),
          _ => null,
        },
        knowsKana: e['knowsKana'] as bool,
        hidden: e['hidden'] as bool,
      ),
  ];
}
