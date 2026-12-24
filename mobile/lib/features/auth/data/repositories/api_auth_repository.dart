import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/session/session_keys.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import 'api_guard.dart';

/// [AuthRepository] backed by the LangLoop API. The session token lives in the
/// Keychain (iOS) or Keystore-encrypted storage (Android).
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._dio, this._storage, {required this.platform});

  final Dio _dio;
  final FlutterSecureStorage _storage;

  /// `ios` or `android`, as the API expects.
  final String platform;

  @override
  Future<String> signUpWithEmail({
    required String email,
    required String password,
  }) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/register',
      data: {
        'email': email,
        'password': password,
        'ageConfirmed': true,
        'acceptTerms': true,
      },
    );
    return res.data!['verificationToken'] as String;
  });

  @override
  Future<AuthUser> verifyEmail({
    required String verificationToken,
    required String code,
  }) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/verify-email',
      data: {
        'verificationToken': verificationToken,
        'code': code,
        'platform': platform,
      },
    );
    return _saveSession(res.data!);
  });

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/login',
      data: {'email': email, 'password': password, 'platform': platform},
    );
    return _saveSession(res.data!);
  });

  // Google sign-in needs a developer account first; the buttons are hidden.
  @override
  Future<AuthUser> signInWithGoogle() async =>
      throw const AuthException('Đăng nhập bằng Google chưa sẵn sàng.');

  @override
  Future<AuthUser> signInWithFacebook() async =>
      throw const AuthException('Đăng nhập bằng Facebook chưa sẵn sàng.');

  @override
  Future<AuthUser?> restoreSession() async {
    try {
      final saved = await _storage.read(key: SessionKeys.user);
      if (saved == null ||
          await _storage.read(key: SessionKeys.token) == null) {
        return null;
      }
      return _user(jsonDecode(saved) as Map<String, dynamic>);
    } on PlatformException {
      // The OS can lose the encryption key, e.g. after restoring a backup to
      // another phone. The saved session is unusable then.
      await _storage.deleteAll();
      return null;
    }
  }

  @override
  Future<bool> isSessionActive() async {
    final token = await _storage.read(key: SessionKeys.token);
    if (token == null) return false;
    try {
      await _dio.get<void>('/v1/me', options: _bearer(token));
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) return true;
      // The user may have signed in again while this request was running.
      if (await _storage.read(key: SessionKeys.token) == token) {
        await _clearSession();
      }
      return false;
    }
  }

  @override
  Future<void> signOut() async {
    final token = await _storage.read(key: SessionKeys.token);
    await _clearSession();
    if (token == null) return;
    await guardApi(
      () => _dio.post<void>('/v1/auth/logout', options: _bearer(token)),
    );
  }

  Future<AuthUser> _saveSession(Map<String, dynamic> session) async {
    final user = session['user'] as Map<String, dynamic>;
    await _storage.write(
      key: SessionKeys.token,
      value: session['token'] as String,
    );
    await _storage.write(key: SessionKeys.user, value: jsonEncode(user));
    return _user(user);
  }

  Future<void> _clearSession() async {
    for (final key in SessionKeys.all) {
      await _storage.delete(key: key);
    }
  }

  static Options _bearer(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  static AuthUser _user(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    provider: AuthProvider.email,
    email: json['email'] as String,
    displayName: json['displayName'] as String,
  );
}
