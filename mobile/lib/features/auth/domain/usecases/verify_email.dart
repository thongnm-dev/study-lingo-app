import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/failure.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class VerifyEmailParams extends Equatable {
  const VerifyEmailParams({
    required this.verificationToken,
    required this.code,
  });
  final String verificationToken;
  final String code;

  @override
  List<Object?> get props => [verificationToken, code];
}

/// Creates the account once the emailed code is right, and signs the user in.
class VerifyEmailUseCase extends UseCase<AuthUser, VerifyEmailParams> {
  const VerifyEmailUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthUser>> call(VerifyEmailParams params) async {
    try {
      return Right(
        await _repository.verifyEmail(
          verificationToken: params.verificationToken,
          code: params.code,
        ),
      );
    } on AuthException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
