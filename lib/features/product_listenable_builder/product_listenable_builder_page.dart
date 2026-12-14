import 'package:flutter/material.dart';

import '../product/domain/repositories/product_repository.dart';
import '../product/presentation/widgets/product_list_body.dart';
import '../product_notify_listeners/product_controller.dart';

/// ตัวอย่างการฟัง ChangeNotifier ด้วย ListenableBuilder
class ProductListenableBuilderPage extends StatefulWidget {
  const ProductListenableBuilderPage({required this.repository, super.key});

  final ProductRepository repository;

  @override
  State<ProductListenableBuilderPage> createState() =>
      _ProductListenableBuilderPageState();
}

class _ProductListenableBuilderPageState
    extends State<ProductListenableBuilderPage> {
  late final ProductController _controller;

  @override
  void initState() {
    super.initState();
    // สร้าง Controller ประจำหน้าและเริ่มโหลดครั้งเดียว
    _controller = ProductController(widget.repository)..fetchProducts();
  }

  @override
  void dispose() {
    // หน้านี้สร้าง Controller จึงเป็นเจ้าของและต้องปิดเอง
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการสินค้าแบบ ListenableBuilder'),
        actions: [
          IconButton(
            tooltip: 'โหลดสินค้าใหม่',
            onPressed: _controller.fetchProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      // ListenableBuilder จัดการ listener และเรียก builder เมื่อ Controller แจ้ง
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          return ProductListBody(
            isLoading: _controller.isLoading,
            errorMessage: _controller.errorMessage,
            products: _controller.products,
            onRetry: _controller.fetchProducts,
          );
        },
      ),
    );
  }
}
