import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_training/core/network/api_service.dart';
import 'package:flutter_training/features/home/home_page.dart';
import 'package:flutter_training/features/product/product_model.dart';
import 'package:flutter_training/features/product_notify_listeners/product_page.dart';
import 'package:flutter_training/features/product/product_repository.dart';

void main() {
  testWidgets('opens both lessons from Home and retries a failed load', (
    tester,
  ) async {
    final repository = _FakeProductRepository();
    await tester.pumpWidget(
      MaterialApp(home: HomePage(repository: repository)),
    );
    await tester.pumpAndSettle();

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
  _FakeProductRepository() : super(ApiService(Dio()));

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
