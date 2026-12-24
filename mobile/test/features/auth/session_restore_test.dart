import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/session_restore.dart';
import 'package:study_lingo/config/di/service_locator.dart';
import 'package:study_lingo/core/session/current_user.dart';
import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/test_di.dart';

void main() {
  setUp(useTestServiceLocator);

  testWidgets('restores the saved user and signs out once revoked', (
    tester,
  ) async {
    final auth = getIt<AuthRepository>() as FakeAuthRepository
      ..saved = FakeAuthRepository.user;
    await restoreSession();
    expect(getIt<CurrentUser>().value, FakeAuthRepository.user);

    await signOutIfRevoked();
    expect(getIt<CurrentUser>().value, FakeAuthRepository.user);

    auth.sessionActive = false;
    await signOutIfRevoked();
    expect(getIt<CurrentUser>().value, isNull);
  });
}
