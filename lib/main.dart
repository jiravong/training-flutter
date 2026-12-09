import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_training/app_dependencies.dart';

import 'core/network/api_service.dart';
import 'features/login/login_page.dart';
import 'features/login/login_repository.dart';
import 'features/product/product_page.dart';
import 'features/product/product_repository.dart';

// จุดเริ่มต้นของแอป สร้างส่วนที่ใช้ร่วมกันก่อนส่งให้หน้าจอ
void main() {
  // ตั้ง URL หลักและกำหนดเวลารอเชื่อมต่อกับเวลารอรับข้อมูลแยกกัน
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // ส่ง ApiService ตัวเดียวให้ทั้งสอง Repository ผ่าน constructor injection
  final api = ApiService(dio);
  final dependencies = AppDependencies(api);
  runApp(
    TrainingApp(
      repository: dependencies.productRepository,
      loginRepository: dependencies.loginRepository,
    ),
  );
}

/// วิดเจ็ตระดับบนสุดกำหนดธีมและหน้าแรกของแอป
class TrainingApp extends StatelessWidget {
  const TrainingApp({
    required this.repository,
    required this.loginRepository,
    super.key,
  });

  final ProductRepository repository;
  final LoginRepository loginRepository;

  @override
  Widget build(BuildContext context) {
    // MaterialApp เตรียมธีมและ Navigator ให้กับหน้าที่อยู่ภายใน
    return MaterialApp(
      title: 'Flutter Training Shop',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      // home คือหน้าแรก ส่วน destinationBuilder สร้างหน้าสินค้าเมื่อ Login สำเร็จ
      home: LoginPage(
        repository: loginRepository,
        destinationBuilder: (_) => ProductPage(repository: repository),
      ),
    );
  }
}
