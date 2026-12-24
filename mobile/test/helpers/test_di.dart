import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/config/di/service_locator.dart';
import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';

import 'fake_auth_repository.dart';

/// Wires up the production stub/in-memory dependencies for widget tests so
/// pages can resolve `getIt<T>()` calls. Sign-in uses [FakeAuthRepository]
/// because the real one needs the API. Use in setUp/tearDown:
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
  addTearDown(resetServiceLocator);
  await loadCatalog();
}
