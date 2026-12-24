import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../../../../core/session/current_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/enrollment.dart';
import '../../domain/repositories/account_repository.dart';

class AccountState extends Equatable {
  const AccountState({
    this.account,
    this.allEnrollments = const [],
    this.errorMessage,
  });

  /// Null until loaded, and when signed out.
  final Account? account;

  /// Last opened first, including hidden languages.
  final List<Enrollment> allEnrollments;

  /// Set when nothing could be loaded.
  final String? errorMessage;

  AccountSettings get settings => account?.settings ?? const AccountSettings();

  List<Enrollment> get enrollments => [
    for (final e in allEnrollments)
      if (!e.hidden) e,
  ];

  Enrollment? enrollment(String lang) =>
      allEnrollments.where((e) => e.lang == lang).firstOrNull;

  bool studies(String lang) => enrollment(lang)?.hidden == false;

  @override
  List<Object?> get props => [account, allEnrollments, errorMessage];
}

/// The signed-in user's account and study languages, shared by the whole app.
/// Drives the theme, text size, overview and language centers. Changes go to
/// the server first and throw an [AuthException] when they fail, so the screen
/// keeps the old value and shows the message.
class AccountCubit extends Cubit<AccountState> {
  AccountCubit(this._repository, this._user) : super(const AccountState()) {
    _user.addListener(_onUserChanged);
  }

  final AccountRepository _repository;
  final CurrentUser _user;

  void _onUserChanged() {
    if (_user.value == null) emit(const AccountState());
  }

  /// Shows what was saved on this device, without the network.
  Future<void> restore() async {
    if (_user.value == null) return;
    if (await _repository.cached() case (final account, final enrollments)) {
      emit(AccountState(account: account, allEnrollments: enrollments));
    }
  }

  Future<void> load() async {
    final user = _user.value;
    if (user == null) return;
    if (state.errorMessage != null) emit(const AccountState());
    try {
      final account = _repository.account();
      final enrollments = _repository.enrollments();
      await Future.wait([account, enrollments]);
      if (!identical(_user.value, user)) return;
      emit(
        AccountState(account: await account, allEnrollments: await enrollments),
      );
    } on AuthException catch (e) {
      // Keep showing saved data when the network is down.
      if (state.account == null && identical(_user.value, user)) {
        emit(AccountState(errorMessage: e.message));
      }
    }
  }

  Future<void> update({
    String? displayName,
    String? timezone,
    ThemeMode? theme,
    TextSize? textSize,
    bool? reduceMotion,
    bool? soundEffects,
    bool? autoplayAudio,
  }) async {
    final account = await _repository.updateAccount(
      displayName: displayName,
      timezone: timezone,
      theme: theme,
      textSize: textSize,
      reduceMotion: reduceMotion,
      soundEffects: soundEffects,
      autoplayAudio: autoplayAudio,
    );
    if (_user.value == null) return;
    emit(AccountState(account: account, allEnrollments: state.allEnrollments));
  }

  Future<void> saveEnrollment(
    String lang, {
    StudyReason? reason,
    int? dailyMinutes,
    bool? knowsKana,
    bool? hidden,
  }) async {
    await _repository.saveEnrollment(
      lang,
      reason: reason,
      dailyMinutes: dailyMinutes,
      knowsKana: knowsKana,
      hidden: hidden,
    );
    await _reloadEnrollments();
  }

  /// Only changes the order on the overview, so a failure is not shown.
  Future<void> openCenter(String lang) async {
    try {
      await _repository.openCenter(lang);
      await _reloadEnrollments();
    } on AuthException {
      return;
    }
  }

  Future<void> _reloadEnrollments() async {
    final enrollments = await _repository.enrollments();
    if (_user.value == null) return;
    emit(AccountState(account: state.account, allEnrollments: enrollments));
  }

  @override
  Future<void> close() {
    _user.removeListener(_onUserChanged);
    return super.close();
  }
}
