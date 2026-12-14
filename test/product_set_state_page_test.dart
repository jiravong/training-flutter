import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_training/app_pages.dart';
import 'package:flutter_training/app_routes.dart';
import 'package:flutter_training/features/home/home_page.dart';
import 'package:flutter_training/features/login/domain/repositories/login_repository.dart';
import 'package:flutter_training/features/product/domain/entities/product.dart';
import 'package:flutter_training/features/product_notify_listeners/product_controller.dart';
import 'package:flutter_training/features/product_notify_listeners/product_page.dart';
import 'package:flutter_training/main.dart';
import 'package:flutter_training/features/product/domain/repositories/product_repository.dart';

void main() {
  testWidgets('opens Login first, then both named lessons from Home', (
    tester,
  ) async {
    final repository = _FakeProductRepository();
    await tester.pumpWidget(
      TrainingApp(
        routes: AppPages.routes(
          loginRepository: _FakeLoginRepository(),
          productRepository: repository,
        ),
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

  testWidgets(
    'ListenableBuilder lesson updates after loading and opens detail',
    (tester) async {
      final repository = _FakeProductRepository();
      await tester.pumpWidget(
        MaterialApp(
          initialRoute: AppRoutes.home,
          routes: AppPages.routes(
            loginRepository: _FakeLoginRepository(),
            productRepository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Product · ListenableBuilder'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ListenableBuilder &&
              widget.listenable is ProductController,
        ),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      repository.exampleLoad.completeError(StateError('Fake failure'));
      await tester.pumpAndSettle();
      expect(find.text('ไม่สามารถโหลดสินค้าได้'), findsOneWidget);

      await tester.tap(find.text('ลองอีกครั้ง'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Training product'));
      await tester.pumpAndSettle();
      expect(find.text('รายละเอียดสินค้า'), findsOneWidget);
    },
  );
}

class _FakeProductRepository implements ProductRepository {
  final exampleLoad = Completer<List<Product>>();
  int _calls = 0;

  @override
  Future<List<Product>> getProducts() async {
    // คำขอแรกมาจากหน้า setState ให้เทสต์เลือกเวลาที่ API ตอบกลับได้
    if (++_calls == 1) return exampleLoad.future;
    return const [
      Product(
        id: 1,
        title: 'Training product',
        price: 12,
        thumbnail: 'https://example.com/thumbnail.png',
        description: 'Example product',
      ),
    ];
  }
}

class _FakeLoginRepository implements LoginRepository {
  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {}
}
