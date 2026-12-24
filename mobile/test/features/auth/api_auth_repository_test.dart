import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/features/auth/data/repositories/api_auth_repository.dart';
import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';

/// Answers every request with [reply], or fails like a lost network when null.
class _Server implements HttpClientAdapter {
  (int, Object?)? reply;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    final (status, body) =
        reply ??
        (throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        ));
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storage = FlutterSecureStorage();
  const session = {
    'token': 'secret-token',
    'user': {'id': '1', 'email': 'an@example.com', 'displayName': 'an'},
  };
  const expired = {
    'error': {'code': 'SESSION_EXPIRED', 'message': 'Phiên đã hết hạn.'},
  };
  late _Server server;

  ApiAuthRepository build() => ApiAuthRepository(
    Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = server,
    storage,
    platform: 'android',
  );

  Future<ApiAuthRepository> signedIn() async {
    server.reply = (200, session);
    final repository = build();
    await repository.signInWithEmail(email: 'an@example.com', password: 'x');
    return repository;
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = _Server();
  });

  test('keeps the session across app restarts, without the network', () async {
    await signedIn();
    server.reply = null;
    final user = await build().restoreSession();
    expect(user?.email, 'an@example.com');
    expect(await build().isSessionActive(), isTrue);
    expect(server.last?.headers['Authorization'], 'Bearer secret-token');
  });

  test('forgets a session the server revoked', () async {
    final repository = await signedIn();
    server.reply = (401, expired);
    expect(await repository.isSessionActive(), isFalse);
    expect(await repository.restoreSession(), isNull);
  });

  test('keeps the session when the server has a fault', () async {
    final repository = await signedIn();
    server.reply = (500, expired);
    expect(await repository.isSessionActive(), isTrue);
    expect(await repository.restoreSession(), isNotNull);
  });

  test('signs out on the device even when offline', () async {
    final repository = await signedIn();
    server.reply = null;
    await expectLater(repository.signOut(), throwsA(isA<AuthException>()));
    expect(await storage.readAll(), isEmpty);
  });

  test('shows the message sent by the server', () async {
    server.reply = (401, expired);
    await expectLater(
      build().signInWithEmail(email: 'a@b.vn', password: 'x'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Phiên đã hết hạn.',
        ),
      ),
    );
  });
}
