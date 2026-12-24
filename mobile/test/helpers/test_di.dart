import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_lingo/config/di/service_locator.dart';
import 'package:study_lingo/core/session/current_user.dart';
import 'package:study_lingo/features/account/domain/repositories/account_repository.dart';
import 'package:study_lingo/features/account/presentation/bloc/account_cubit.dart';
import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_lingo/features/learning/domain/repositories/study_repository.dart';
import 'package:study_lingo/features/learning/domain/services/sound_player.dart';

import 'fake_account_repository.dart';
import 'fake_auth_repository.dart';
import 'fake_study.dart';

/// Wires up the production stub/in-memory dependencies for widget tests so
/// pages can resolve `getIt<T>()` calls. Sign-in and the account use
/// fakes because the real ones need the API. Use in setUp/tearDown:
///
/// ```dart
/// setUp(useTestServiceLocator);
/// ```
///
/// Singletons created during a test (LocaleCubit, LanguageCubit, repositories)
/// must not leak into the next test, hence the registered tearDown. Also
/// preloads the reference catalogs (see [loadCatalog]) so pages can read
/// `getIt<List<LearningSkill>>()` etc. synchronously, same as production.
Future<void> useTestServiceLocator() async {
  setupServiceLocator();
  getIt.unregister<AuthRepository>();
  getIt.registerSingleton<AuthRepository>(FakeAuthRepository());
  getIt.unregister<AccountRepository>();
  getIt.registerSingleton<AccountRepository>(FakeAccountRepository());
  getIt.unregister<StudyRepository>();
  getIt.registerSingleton<StudyRepository>(FakeStudyRepository());
  getIt.unregister<SoundPlayer>();
  getIt.registerSingleton<SoundPlayer>(FakeSoundPlayer());
  SharedPreferences.setMockInitialValues({});
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('flutter_timezone'),
        (_) async => 'Asia/Tokyo',
      );
  addTearDown(resetServiceLocator);
  await loadCatalog();
}

/// Signs in with the fake account and loads it.
Future<void> signInForTest() async {
  getIt<CurrentUser>().value = FakeAuthRepository.user;
  await getIt<AccountCubit>().load();
}

FakeAccountRepository get fakeAccount =>
    getIt<AccountRepository>() as FakeAccountRepository;

FakeStudyRepository get fakeStudy =>
    getIt<StudyRepository>() as FakeStudyRepository;

FakeSoundPlayer get fakeSound => getIt<SoundPlayer>() as FakeSoundPlayer;
