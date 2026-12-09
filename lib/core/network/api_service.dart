import 'package:dio/dio.dart';

/// รวมการส่ง HTTP request เพื่อให้แต่ละฟีเจอร์ใช้ Dio ผ่านจุดเดียว
class ApiService {
  ApiService(this._dio);

  // ขีดล่างทำให้ตัวแปรนี้เข้าถึงได้เฉพาะในไลบรารีนี้
  final Dio _dio;

  /// ส่ง GET ไปยัง path ที่ต่อจาก baseUrl และรับ JSON แบบ object
  /// queryParameters ใช้ส่งค่าประกอบ เช่น limit และ skip
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    // await รอผลจาก Dio โดยเปิดโอกาสให้แอปทำงานอื่นระหว่างรอ
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: queryParameters,
    );
    // ถ้า response ไม่มีข้อมูล ให้ส่งข้อผิดพลาดกลับไปให้ผู้เรียกจัดการ
    return response.data ?? (throw const FormatException('Empty response'));
  }

  /// ส่ง POST พร้อม JSON ใน request body และอ่าน JSON object จากผลตอบกลับ
  Future<Map<String, dynamic>> post(
    String path, {
    required Map<String, dynamic> data,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(path, data: data);
    return response.data ?? (throw const FormatException('Empty response'));
  }
}
