import 'package:flutter/material.dart' show ThemeMode;

import '../entities/account.dart';
import '../entities/enrollment.dart';

/// The signed-in user's account, devices and study languages. Every call
/// throws an `AuthException` with a message to show when it fails.
abstract class AccountRepository {
  /// What the server answered last time, or null when there is nothing saved.
  Future<(Account, List<Enrollment>)?> cached();

  Future<Account> account();

  /// Changes only the values given.
  Future<Account> updateAccount({
    String? displayName,
    String? timezone,
    ThemeMode? theme,
    TextSize? textSize,
    bool? reduceMotion,
    bool? soundEffects,
    bool? autoplayAudio,
  });

  /// Keeps this device signed in and signs out all others.
  Future<void> changePassword({required String current, required String next});

  Future<List<Device>> devices();

  Future<void> signOutDevice(String id);

  /// Last opened first, including hidden languages.
  Future<List<Enrollment>> enrollments();

  /// Adds the language, or changes only the values given.
  Future<void> saveEnrollment(
    String lang, {
    StudyReason? reason,
    int? dailyMinutes,
    bool? knowsKana,
    bool? hidden,
  });

  /// Moves the language to the front of [enrollments].
  Future<void> openCenter(String lang);

  /// Level codes of [lang], lowest first.
  Future<List<String>> levels(String lang);
}
