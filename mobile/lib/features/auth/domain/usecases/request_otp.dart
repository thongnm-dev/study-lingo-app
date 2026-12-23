import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/failure.dart';
import '../repositories/auth_repository.dart' show AuthException;
import '../repositories/password_reset_repository.dart';

class RequestOtpParams extends Equatable {
  const RequestOtpParams({required this.email});
  final String email;

  @override
  List<Object?> get props => [email];
}

class RequestOtpUseCase extends UseCase<String, RequestOtpParams> {
  const RequestOtpUseCase(this._repository);

  final PasswordResetRepository _repository;

  @override
  Future<Either<Failure, String>> call(RequestOtpParams params) async {
    try {
      return Right(await _repository.requestOtp(email: params.email));
    } on AuthException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
