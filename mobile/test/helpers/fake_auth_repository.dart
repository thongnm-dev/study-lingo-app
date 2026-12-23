import 'package:study_lingo/features/auth/domain/entities/auth_user.dart';
import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';

/// Offline [AuthRepository] for widget tests. The code is always `123456`.
class FakeAuthRepository implements AuthRepository {
  static const user = AuthUser(
    id: 'u',
    provider: AuthProvider.email,
    email: 'an@example.com',
    displayName: 'an',
  );

  AuthUser? saved;
  bool sessionActive = true;

  @override
  Future<String> signUpWithEmail({
    required String email,
    required String password,
  }) async => 'token';

  @override
  Future<AuthUser> verifyEmail({
    required String verificationToken,
    required String code,
  }) async {
    if (code != '123456') {
      throw const AuthException('Mã không đúng hoặc đã hết hạn.');
    }
    return saved = user;
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async => saved = user;

  @override
  Future<AuthUser> signInWithGoogle() => throw UnimplementedError();

  @override
  Future<AuthUser> signInWithFacebook() => throw UnimplementedError();

  @override
  Future<AuthUser?> restoreSession() async => saved;

  @override
  Future<bool> isSessionActive() async => sessionActive;

  @override
  Future<void> signOut() async => saved = null;
}
