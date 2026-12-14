import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'features/home/home_page.dart';
import 'features/login/domain/repositories/login_repository.dart';
import 'features/login/presentation/login_page.dart';
import 'features/product/domain/entities/product.dart';
import 'features/product/domain/repositories/product_repository.dart';
import 'features/product/presentation/product_detail_page.dart';
import 'features/product_listenable_builder/product_listenable_builder_page.dart';
import 'features/product_notify_listeners/product_page.dart';
import 'features/product_set_state/product_set_state_page.dart';

/// จับคู่ชื่อ route กับฟังก์ชันสร้างหน้าให้ MaterialApp
class AppPages {
  static Map<String, WidgetBuilder> routes({
    required LoginRepository loginRepository,
    required ProductRepository productRepository,
  }) {
    return {
      AppRoutes.login: (_) => LoginPage(repository: loginRepository),
      AppRoutes.home: (_) => const HomePage(),
      // ทุกบทเรียนดึงข้อมูลผ่าน ProductRepository ตัวเดียวกัน
      AppRoutes.productSetState: (_) =>
          ProductSetStatePage(repository: productRepository),
      AppRoutes.productNotifyListeners: (_) =>
          ProductPage(repository: productRepository),
      AppRoutes.productListenableBuilder: (_) =>
          ProductListenableBuilderPage(repository: productRepository),
      AppRoutes.productDetail: (context) {
        // อ่านสินค้าที่หน้ารายการส่งมาผ่าน arguments ของ Navigator
        final args = ModalRoute.of(context)?.settings.arguments;
        return ProductDetailPage(product: args is Product ? args : null);
      },
    };
  }
}
