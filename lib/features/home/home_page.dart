import 'package:flutter/material.dart';

import '../product/product_repository.dart';
import '../product_notify_listeners/product_page.dart';
import '../product_set_state/product_set_state_page.dart';

/// หน้าแรกหลัง Login ให้ผู้เรียนเลือกบทเรียนจัดการสถานะของหน้าสินค้า
class HomePage extends StatelessWidget {
  const HomePage({required this.repository, super.key});

  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เลือกบทเรียน')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // push เปิดบทเรียนทับ Home เพื่อให้ย้อนกลับมาเลือกอีกบทได้
          FilledButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => ProductSetStatePage(repository: repository),
              ),
            ),
            child: const Text('Product · setState'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => ProductPage(repository: repository),
              ),
            ),
            child: const Text('Product · notifyListeners'),
          ),
        ],
      ),
    );
  }
}
