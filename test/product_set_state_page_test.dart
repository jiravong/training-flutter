import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_training/core/network/api_service.dart';
import 'package:flutter_training/features/home/home_page.dart';
import 'package:flutter_training/features/login/login_repository.dart';
import 'package:flutter_training/features/product/product_model.dart';
import 'package:flutter_training/features/product_notify_listeners/product_page.dart';
import 'package:flutter_training/main.dart';
import 'package:flutter_training/features/product/product_repository.dart';

void main() {
  testWidgets('opens Login first, then both named lessons from Home', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(() => dio.close(force: true));
    final api = ApiService(dio);
    final repository = _FakeProductRepository(api);
    await tester.pumpWidget(
      TrainingApp(
        repository: repository,
        loginRepository: _FakeLoginRepository(api),
      ),
    );
    await tester.pumpAndSettle();

    // ตรวจหน้าแรกที่ initialRoute เปิด แล้ว Login เพื่อเปลี่ยนเป็น Home
    expect(find.byType(HomePage), findsNothing);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'emilys');
    await tester.enterText(fields.at(1), 'emilyspass');
    await tester.tap(find.widgetWithText(FilledButton, 'เข้าสู่ระบบ'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(
      Navigator.of(tester.element(find.byType(HomePage))).canPop(),
      isFalse,
    );

    await tester.tap(find.text('Product · setState'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.exampleLoad.completeError(StateError('Fake failure'));
    await tester.pumpAndSettle();
    expect(find.text('ไม่สามารถโหลดสินค้าได้'), findsOneWidget);

    await tester.tap(find.text('ลองอีกครั้ง'));
    await tester.pumpAndSettle();
    expect(find.text('Training product'), findsOneWidget);

    await tester.tap(find.text('Training product'));
    await tester.pumpAndSettle();
    expect(find.text('รายละเอียดสินค้า'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);

    await tester.tap(find.text('Product · notifyListeners'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductPage), findsOneWidget);
    expect(find.text('Training product'), findsOneWidget);
  });
}

class _FakeProductRepository extends ProductRepository {
  _FakeProductRepository(super.api);

  final exampleLoad = Completer<List<ProductModel>>();
  int _calls = 0;

  @override
  Future<List<ProductModel>> getProducts() async {
    // คำขอแรกมาจากหน้า setState ให้เทสต์เลือกเวลาที่ API ตอบกลับได้
    if (++_calls == 1) return exampleLoad.future;
    return const [
      ProductModel(
        id: 1,
        title: 'Training product',
        price: 12,
        thumbnail: 'https://example.com/thumbnail.png',
        description: 'Example product',
      ),
    ];
  }
}

class _FakeLoginRepository extends LoginRepository {
  _FakeLoginRepository(super.api);

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {}
}
