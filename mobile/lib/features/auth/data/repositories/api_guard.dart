import 'package:dio/dio.dart';

import '../../domain/repositories/auth_repository.dart' show AuthException;

/// Runs an API call and turns a [DioException] into an [AuthException] whose
/// message can be shown to the user. The backend already sends a Vietnamese
/// message for every expected error.
Future<T> guardApi<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    final body = e.response?.data;
    if (body case {'error': {'message': final String message}}) {
      throw AuthException(
        message,
        status: e.response?.statusCode,
        fields: switch (body) {
          {
            'error': {'details': {'fields': final Map<String, dynamic> fields}},
          } =>
            fields.cast<String, String>(),
          _ => const {},
        },
      );
    }
    throw AuthException(
      e.response == null
          ? 'Không kết nối được máy chủ. Bạn kiểm tra mạng rồi thử lại nhé.'
          : 'Có lỗi xảy ra. Bạn thử lại nhé.',
      status: e.response?.statusCode,
    );
  }
}
