import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_training/core/network/base_options.dart';
import 'package:flutter_training/features/home/home_page.dart';
import 'package:flutter_training/features/product/domain/entities/product.dart';
import 'package:flutter_training/features/product/presentation/product_detail_page.dart';

import 'app_dependencies.dart';
import 'app_pages.dart';
import 'app_routes.dart';
import 'core/network/api_service.dart';
import 'core/network/interceptors/network_logging_interceptor.dart';

// จุดเริ่มต้นของแอป สร้างส่วนที่ใช้ร่วมกันก่อนส่งให้หน้าจอ
void main() {
  // ตั้ง URL หลักและกำหนดเวลารอเชื่อมต่อกับเวลารอรับข้อมูลแยกกัน
  final dio = Dio(baseOptionsDio());

  dio.interceptors.add(loggerInterceptor());

  // ประกอบ Repository และตาราง route ก่อนสร้างวิดเจ็ตหลัก
  final dependencies = AppDependencies(ApiService(dio));
  final routes = AppPages.routes(
    loginRepository: dependencies.loginRepository,
    productRepository: dependencies.productRepository,
  );
  runApp(TrainingApp(routes: routes));
}

/// วิดเจ็ตระดับบนสุดกำหนดธีมและ route เริ่มต้นของแอป
class TrainingApp extends StatelessWidget {
  const TrainingApp({required this.routes, super.key});

  final Map<String, WidgetBuilder> routes;

  @override
  Widget build(BuildContext context) {
    // MaterialApp เตรียมธีมและ Navigator ให้กับหน้าที่อยู่ภายใน
    return MaterialApp(
      title: 'Flutter Training Shop',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      // initialRoute เลือกชื่อเส้นทางที่ Navigator เปิดเมื่อเริ่มแอป
      initialRoute: AppRoutes.login,
      routes: routes,
    );
  }
}
