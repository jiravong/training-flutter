import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_training/app_dependencies.dart';
import 'package:flutter_training/core/network/api_service.dart';
import 'package:flutter_training/app_pages.dart';
import 'package:flutter_training/main.dart';

void main() {
  // ทดสอบฟอร์ม การลองใหม่หลังรหัสผิด และการเปิดรายละเอียดสินค้า
  testWidgets('validates login, retries, and opens the selected detail', (
    tester,
  ) async {
    // ใช้ interceptor ตอบข้อมูลจำลองเพื่อให้เทสต์รันได้โดยไม่ต้องเรียก DummyJSON
    var loginSucceeded = false;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/auth/login') {
              expect(options.method, 'POST');
              final data = options.data as Map<String, dynamic>;
              expect(data['username'], 'emilys');
              if (data['password'] == 'wrong') {
                handler.reject(
                  DioException.badResponse(
                    statusCode: 400,
                    requestOptions: options,
                    response: Response(
                      requestOptions: options,
                      statusCode: 400,
                    ),
                  ),
                );
                return;
              }
              expect(data['password'], 'emilyspass');
              loginSucceeded = true;
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  data: {'accessToken': 'fake-token'},
                ),
              );
              return;
            }
            // ยืนยันว่า Repository ขอข้อมูลจาก endpoint ที่คาดไว้
            expect(options.path, '/products');
            expect(loginSucceeded, isTrue);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                data: {
                  'products': [
                    {
                      'id': 1,
                      'title': 'Training product',
                      'price': 12,
                      'thumbnail': 'https://example.com/thumbnail.png',
                      'description': 'Example product description',
                    },
                  ],
                },
              ),
            );
          },
        ),
      );
    // ปิด Dio หลังจบเทสต์เพื่อคืนทรัพยากร
    addTearDown(() => dio.close(force: true));

    // ประกอบหน้าเหมือนใน main โดยส่ง Repository ที่ใช้ Dio จำลอง
    final dependencies = AppDependencies(ApiService(dio));
    await tester.pumpWidget(
      TrainingApp(
        routes: AppPages.routes(
          loginRepository: dependencies.loginRepository,
          productRepository: dependencies.productRepository,
        ),
      ),
    );

    final loginButton = find.widgetWithText(FilledButton, 'เข้าสู่ระบบ');
    final fields = find.byType(TextFormField);

    // ล้างค่าบัญชีตัวอย่างที่กรอกไว้ แล้วตรวจ validation ของฟอร์ม
    await tester.enterText(fields.at(0), '');
    await tester.enterText(fields.at(1), '');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('กรุณากรอกชื่อผู้ใช้'), findsOneWidget);
    expect(find.text('กรุณากรอกรหัสผ่าน'), findsOneWidget);

    await tester.enterText(fields.at(0), 'emilys');
    await tester.enterText(fields.at(1), 'wrong');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง'), findsOneWidget);

    await tester.enterText(fields.at(1), 'emilyspass');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Product · notifyListeners'));
    await tester.pumpAndSettle();
    // ตรวจผลที่ชั้น Data แปลงจาก JSON และราคาที่หน้าแสดง
    expect(find.text('รายการสินค้า'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Training product'), findsOneWidget);
    expect(find.text(r'$12.00'), findsOneWidget);

    // จำลองการแตะรายการ รอให้เปลี่ยนหน้าเสร็จ แล้วตรวจคำอธิบายสินค้า
    await tester.tap(find.text('Training product'));
    await tester.pumpAndSettle();
    expect(find.text('Example product description'), findsOneWidget);
  });
}
