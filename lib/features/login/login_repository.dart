import '../../core/network/api_service.dart';

/// ส่งข้อมูลบัญชีให้ DummyJSON ตรวจสอบและยืนยันว่าได้รับ access token
class LoginRepository {
  LoginRepository(this._api);

  final ApiService _api;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    final response = await _api.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );

    // บทนี้ตรวจ token เพื่อยืนยันผลการเข้าสู่ระบบ ส่วนการเก็บ token เป็นบทต่อยอด
    final token = response['accessToken'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('Missing access token');
    }
  }
}
