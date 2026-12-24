import 'package:flutter/material.dart' show ThemeMode;
import 'package:study_lingo/features/account/domain/entities/account.dart';
import 'package:study_lingo/features/account/domain/entities/enrollment.dart';
import 'package:study_lingo/features/account/domain/repositories/account_repository.dart';
import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';

/// In-memory [AccountRepository] for widget tests. Set [offline] to make every
/// call fail like a lost network.
class FakeAccountRepository implements AccountRepository {
  bool offline = false;
  String password = 'mat-khau-1';
  Account current = const Account(
    id: 'u',
    email: 'an@example.com',
    displayName: 'an',
    timezone: 'Asia/Ho_Chi_Minh',
  );
  List<Enrollment> languages = [
    const Enrollment(lang: 'ja', level: 'N5', dailyMinutes: 20),
    const Enrollment(lang: 'en', level: 'A1', dailyMinutes: 10),
  ];
  List<Device> signedIn = [
    for (final (id, platform) in [('d1', 'android'), ('d2', 'web')])
      Device(
        id: id,
        platform: platform,
        current: id == 'd1',
        createdAt: DateTime.utc(2026, 12, 1),
        lastSeenAt: DateTime.utc(2026, 12, 20),
      ),
  ];

  void _check() {
    if (offline) throw const AuthException('Không kết nối được máy chủ.');
  }

  @override
  Future<(Account, List<Enrollment>)?> cached() async => null;

  @override
  Future<Account> account() async {
    _check();
    return current;
  }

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
    _check();
    return current = Account(
      id: current.id,
      email: current.email,
      displayName: displayName ?? current.displayName,
      timezone: timezone ?? current.timezone,
      settings: AccountSettings(
        theme: theme ?? current.settings.theme,
        textSize: textSize ?? current.settings.textSize,
        reduceMotion: reduceMotion ?? current.settings.reduceMotion,
        soundEffects: soundEffects ?? current.settings.soundEffects,
        autoplayAudio: autoplayAudio ?? current.settings.autoplayAudio,
      ),
    );
  }

  @override
  Future<void> changePassword({
    required String current,
    required String next,
  }) async {
    _check();
    if (current != password) {
      throw const AuthException(
        'Dữ liệu chưa hợp lệ.',
        fields: {'currentPassword': 'Mật khẩu hiện tại chưa đúng.'},
      );
    }
    password = next;
    signedIn = [signedIn.first];
  }

  @override
  Future<List<Device>> devices() async {
    _check();
    return signedIn;
  }

  @override
  Future<void> signOutDevice(String id) async {
    _check();
    signedIn = [
      for (final d in signedIn)
        if (d.id != id) d,
    ];
  }

  @override
  Future<List<Enrollment>> enrollments() async {
    _check();
    return languages;
  }

  @override
  Future<void> saveEnrollment(
    String lang, {
    StudyReason? reason,
    int? dailyMinutes,
    bool? knowsKana,
    bool? hidden,
  }) async {
    _check();
    final before = languages.where((e) => e.lang == lang).firstOrNull;
    final saved = Enrollment(
      lang: lang,
      level: const {'en': 'A1', 'ja': 'N5', 'zh': 'HSK 1'}[lang]!,
      reason: reason ?? before?.reason,
      dailyMinutes: dailyMinutes ?? before?.dailyMinutes ?? 10,
      knowsKana: knowsKana ?? before?.knowsKana ?? false,
      hidden: hidden ?? before?.hidden ?? false,
    );
    languages = [
      for (final e in languages) e.lang == lang ? saved : e,
      if (before == null) saved,
    ];
  }

  @override
  Future<void> openCenter(String lang) async {
    _check();
    languages = [
      ...languages.where((e) => e.lang == lang),
      ...languages.where((e) => e.lang != lang),
    ];
  }

  @override
  Future<List<String>> levels(String lang) async {
    _check();
    return switch (lang) {
      'ja' => ['N5', 'N4', 'N3', 'N2', 'N1'],
      'zh' => ['HSK 1', 'HSK 2'],
      _ => ['A1', 'A2'],
    };
  }
}
