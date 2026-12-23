import 'package:dartz/dartz.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/failure.dart';
import '../repositories/auth_repository.dart';
import 'sign_in_with_email.dart';

class SignUpWithEmailUseCase extends UseCase<String, EmailPasswordParams> {
  const SignUpWithEmailUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, String>> call(EmailPasswordParams params) async {
    try {
      final verificationToken = await _repository.signUpWithEmail(
        email: params.email,
        password: params.password,
      );
      return Right(verificationToken);
    } on AuthException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
