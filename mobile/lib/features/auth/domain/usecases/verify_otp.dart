import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/failure.dart';
import '../repositories/auth_repository.dart' show AuthException;
import '../repositories/password_reset_repository.dart';

class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({required this.verificationToken, required this.code});
  final String verificationToken;
  final String code;

  @override
  List<Object?> get props => [verificationToken, code];
}

class VerifyOtpUseCase extends UseCase<String, VerifyOtpParams> {
  const VerifyOtpUseCase(this._repository);

  final PasswordResetRepository _repository;

  @override
  Future<Either<Failure, String>> call(VerifyOtpParams params) async {
    try {
      final token = await _repository.verifyOtp(
        verificationToken: params.verificationToken,
        code: params.code,
      );
      return Right(token);
    } on AuthException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
