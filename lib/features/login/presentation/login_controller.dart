import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../domain/repositories/login_repository.dart';

/// ดูแลสถานะการส่งฟอร์มและแปลงข้อผิดพลาดเป็นข้อความสำหรับหน้าจอ
class LoginController extends ChangeNotifier {
  LoginController(this._repository);

  final LoginRepository _repository;
  bool _isLoading = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    // กันการส่งซ้ำ เช่น เมื่อผู้ใช้กด Enter ระหว่างรอผล
    if (_isLoading || _disposed) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // await _repository.login(username: username, password: password);
      // return true;
      Dio dio = Dio(
        BaseOptions(
          baseUrl: 'https://dummyjson.com',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'username': username, 'password': password},
      );
      // Dio เก็บ JSON ของผลตอบกลับใน data ซึ่งอาจเป็น null
      final token = response.data?['accessToken'];
      if (token is! String || token.isEmpty) {
        _errorMessage = 'error';
        return false;
      }
      return true;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      _errorMessage = switch (status) {
        400 || 401 => 'ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง',
        _ => 'เข้าสู่ระบบไม่ได้ กรุณาลองอีกครั้ง',
      };
      return false;
    } on LoginFailure catch (failure) {
      _errorMessage = switch (failure) {
        LoginFailure.invalidCredentials => 'ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง',
        LoginFailure.unavailable => 'เข้าสู่ระบบไม่ได้ กรุณาลองอีกครั้ง',
        LoginFailure.invalidResponse =>
          'ได้รับข้อมูลเข้าสู่ระบบไม่ครบ กรุณาลองอีกครั้ง',
      };
      return false;
    } finally {
      // dispose ไม่ยกเลิก HTTP request ที่ส่งไปแล้ว
      // ถ้าผลกลับมาหลังปิด Controller ให้ข้ามการแจ้ง listener
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    // ปิดรับงานใหม่และกันผลจากงานเดิมแจ้ง listener หลังปิด Controller
    _disposed = true;
    // ให้ ChangeNotifier ล้าง listener ที่ยังลงทะเบียนอยู่
    super.dispose();
  }
}
