import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/session/session_keys.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/enrollment.dart';
import '../../domain/repositories/account_repository.dart';
import '../session_api.dart';

/// [AccountRepository] backed by the LangLoop API.
class ApiAccountRepository implements AccountRepository {
  const ApiAccountRepository(this._api, this._storage);

  final SessionApi _api;
  final FlutterSecureStorage _storage;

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
      _account(await _api.send('GET', '/v1/me', cacheKey: SessionKeys.account));

  @override
  Future<Account> updateAccount({
    String? displayName,
    String? timezone,
    ThemeMode? theme,
    TextSize? textSize,
    bool? reduceMotion,
    bool? soundEffects,
    bool? autoplayAudio,
  }) async {
    final settings = {
      'theme': ?theme?.name,
      'textSize': ?textSize?.name,
      'reduceMotion': ?reduceMotion,
      'soundEffects': ?soundEffects,
      'autoplayAudio': ?autoplayAudio,
    };
    return _account(
      await _api.send(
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
  }) => _api.send(
    'POST',
    '/v1/me/password',
    data: {'currentPassword': current, 'password': next},
  );

  @override
  Future<List<Device>> devices() async {
    final data = await _api.send('GET', '/v1/me/sessions');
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
      _api.send('DELETE', '/v1/me/sessions/$id');

  @override
  Future<List<Enrollment>> enrollments() async => _enrollments(
    await _api.send(
      'GET',
      '/v1/enrollments',
      cacheKey: SessionKeys.enrollments,
    ),
  );

  @override
  Future<void> saveEnrollment(
    String lang, {
    StudyReason? reason,
    int? dailyMinutes,
    bool? knowsKana,
    bool? hidden,
  }) => _api.send(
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
      _api.send('POST', '/v1/enrollments/$lang/open');

  @override
  Future<List<String>> levels(String lang) async {
    final data = await _api.send('GET', '/v1/languages');
    final language = _items(data).firstWhere((l) => l['lang'] == lang);
    return [
      for (final level in language['levels'] as List)
        (level as Map<String, dynamic>)['code'] as String,
    ];
  }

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
        // Missing from an answer saved by an earlier version of the app.
        soundEffects: settings['soundEffects'] as bool? ?? true,
        autoplayAudio: settings['autoplayAudio'] as bool? ?? true,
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
