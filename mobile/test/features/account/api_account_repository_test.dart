import 'package:dio/dio.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/core/session/session_keys.dart';
import 'package:study_lingo/features/account/data/repositories/api_account_repository.dart';
import 'package:study_lingo/features/account/data/session_api.dart';
import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';

import '../../helpers/fake_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const me = {
    'id': '1',
    'email': 'an@example.com',
    'displayName': 'An',
    'timezone': 'Asia/Tokyo',
    'settings': {'theme': 'dark', 'textSize': 'large', 'reduceMotion': true},
  };
  const enrollments = {
    'items': [
      {
        'lang': 'ja',
        'level': 'N5',
        'reason': 'exam',
        'dailyMinutes': 20,
        'knowsKana': true,
        'hidden': false,
        'lastOpenedAt': null,
      },
      {
        'lang': 'en',
        'level': 'A1',
        'dailyMinutes': 10,
        'knowsKana': false,
        'hidden': true,
        'lastOpenedAt': null,
      },
    ],
  };
  late FakeServer server;
  late int expired;
  late ApiAccountRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({SessionKeys.token: 'secret'});
    server = FakeServer();
    expired = 0;
    const storage = FlutterSecureStorage();
    repository = ApiAccountRepository(
      SessionApi(
        Dio(BaseOptions(baseUrl: 'http://api.test'))
          ..httpClientAdapter = server,
        storage,
        onSessionExpired: () => expired++,
      ),
      storage,
    );
  });

  test('keeps the last answers for the next start', () async {
    expect(await repository.cached(), isNull);
    server.reply = (200, me);
    final account = await repository.account();
    expect(account.settings.theme, ThemeMode.dark);
    server.reply = (200, enrollments);
    final languages = await repository.enrollments();
    expect(languages.map((e) => e.hidden), [false, true]);

    server.reply = null;
    final (savedAccount, savedLanguages) = (await repository.cached())!;
    expect(savedAccount, account);
    expect(savedLanguages, languages);
  });

  test('sends only the values that change', () async {
    server.reply = (200, me);
    await repository.updateAccount(theme: ThemeMode.dark);
    expect(server.last?.method, 'PATCH');
    expect(server.last?.headers['Authorization'], 'Bearer secret');
    expect(server.last?.data, {
      'settings': {'theme': 'dark'},
    });
    server.reply = (200, const {});
    await repository.saveEnrollment('en', hidden: true);
    expect(server.last?.path, '/v1/enrollments/en');
    expect(server.last?.data, {'hidden': true});
  });

  test('passes on the message of a form field', () async {
    server.reply = (
      400,
      const {
        'error': {
          'code': 'VALIDATION_FAILED',
          'message': 'Dữ liệu chưa hợp lệ.',
          'details': {
            'fields': {'currentPassword': 'Mật khẩu hiện tại chưa đúng.'},
          },
        },
      },
    );
    await expectLater(
      repository.changePassword(current: 'x', next: 'mat-khau-2'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.fields['currentPassword'],
          'field',
          'Mật khẩu hiện tại chưa đúng.',
        ),
      ),
    );
    expect(expired, 0);
  });

  test('reports a session the server no longer accepts', () async {
    server.reply = (401, const {});
    await expectLater(repository.account(), throwsA(isA<AuthException>()));
    expect(expired, 1);
  });
}
