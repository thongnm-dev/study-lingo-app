import 'package:dio/dio.dart';

import '../../domain/repositories/password_reset_repository.dart';
import 'api_guard.dart';

/// [PasswordResetRepository] backed by the LangLoop API.
class ApiPasswordResetRepository implements PasswordResetRepository {
  const ApiPasswordResetRepository(this._dio);

  final Dio _dio;

  @override
  Future<String> requestOtp({required String email}) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/password/forgot',
      data: {'email': email},
    );
    return res.data!['verificationToken'] as String;
  });

  @override
  Future<String> verifyOtp({
    required String verificationToken,
    required String code,
  }) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/password/verify',
      data: {'verificationToken': verificationToken, 'code': code},
    );
    return res.data!['resetToken'] as String;
  });

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) => guardApi(
    () => _dio.post<void>(
      '/v1/auth/password/reset',
      data: {'resetToken': resetToken, 'password': newPassword},
    ),
  );
}
