/// ข้อผิดพลาดที่ชั้นข้อมูลแปลงให้ส่วนแสดงผลนำไปใช้ได้
enum LoginFailure implements Exception {
  invalidCredentials,
  unavailable,
  invalidResponse,
}

/// สัญญาการตรวจสอบชื่อผู้ใช้และรหัสผ่าน
abstract interface class LoginRepository {
  Future<void> login({required String username, required String password});
}
