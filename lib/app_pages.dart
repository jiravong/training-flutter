import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'features/home/home_page.dart';
import 'features/login/login_page.dart';
import 'features/product/product_repository.dart';
import 'features/product_notify_listeners/product_page.dart';
import 'features/product_set_state/product_set_state_page.dart';

/// จับคู่ชื่อ route กับฟังก์ชันสร้างหน้าให้ MaterialApp
class AppPages {
  static Map<String, WidgetBuilder> routes({
    required ProductRepository repository,
  }) {
    return {
      AppRoutes.login: (_) => const LoginPage(),
      AppRoutes.home: (_) => const HomePage(),
      // ส่ง Repository ตัวเดียวกันให้หน้าสินค้าทั้งสองแบบ
      AppRoutes.productSetState: (_) =>
          ProductSetStatePage(repository: repository),
      AppRoutes.productNotifyListeners: (_) =>
          ProductPage(repository: repository),
    };
  }
}
