import 'package:dio/dio.dart';

import '../../../../core/network/api_service.dart';
import '../../domain/repositories/login_repository.dart';

/// ตรวจบัญชีกับ DummyJSON และแปลงข้อผิดพลาด HTTP เป็น LoginFailure
class LoginRepositoryImpl implements LoginRepository {
  LoginRepositoryImpl(this._api);

  final ApiService _api;

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _api.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      );

      // ตรวจ token เพื่อยืนยันผล ส่วนการเก็บ token เป็นบทต่อยอด
      final token = response['accessToken'];
      if (token is! String || token.isEmpty) {
        throw LoginFailure.invalidResponse;
      }
    } on DioException catch (error) {
      throw switch (error.response?.statusCode) {
        400 || 401 => LoginFailure.invalidCredentials,
        _ => LoginFailure.unavailable,
      };
    } on FormatException {
      throw LoginFailure.invalidResponse;
    }
  }
}
