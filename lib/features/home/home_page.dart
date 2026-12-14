import 'package:flutter/material.dart';

import '../../app_routes.dart';

/// หน้าแรกหลัง Login ให้ผู้เรียนเลือกบทเรียนจัดการสถานะของหน้าสินค้า
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เลือกบทเรียน')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // pushNamed เปิดบทเรียนจากชื่อ route ทับ Home เพื่อให้ย้อนกลับมาเลือกอีกบทได้
          FilledButton(
            onPressed: () =>
                Navigator.of(context)
                    .pushNamed<void>(AppRoutes.productSetState),
            child: const Text('Product · setState'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () =>
                Navigator.of(context)
                    .pushNamed<void>(AppRoutes.productNotifyListeners),
            child: const Text('Product · notifyListeners'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () =>
                Navigator.of(context)
                    .pushNamed<void>(AppRoutes.productListenableBuilder),
            child: const Text('Product · ListenableBuilder'),
          ),
        ],
      ),
    );
  }
}
