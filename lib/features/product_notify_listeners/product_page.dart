import 'package:flutter/material.dart';

import 'product_controller.dart';
import '../product/domain/repositories/product_repository.dart';
import '../product/presentation/widgets/product_list_body.dart';

/// แสดงรายการสินค้าและรับการโต้ตอบโดยใช้ StatefulWidget
class ProductPage extends StatefulWidget {
  const ProductPage({required this.repository, super.key});

  final ProductRepository repository;

  @override
  // Flutter เรียกเมธอดนี้เพื่อสร้าง State ประจำหน้าจอ
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  // late ให้กำหนดค่าใน initState และ final ให้ใช้ Controller ตัวเดิมตลอดอายุหน้า
  late final ProductController _controller;

  @override
  // Flutter เรียกครั้งแรกเมื่อสร้าง State เพื่อเตรียม Controller และเริ่มโหลด
  void initState() {
    super.initState();
    // เครื่องหมาย .. เรียกหลายเมธอดบน Controller ตัวเดียว
    // เริ่มโหลดก่อนเฟรมแรก และลงทะเบียนรับการเปลี่ยนสถานะครั้งถัดไป
    _controller = ProductController(widget.repository)
      ..fetchProducts()
      ..addListener(_onProductsChanged);
  }

  void _onProductsChanged() {
    // ข้อมูลเปลี่ยนใน Controller แล้ว จึงใช้ setState เพื่อให้ Flutter เรียก build ใหม่
    setState(() {});
  }

  @override
  // ยกเลิกการฟังและคืนทรัพยากรเมื่อหน้านี้ถูกถอดออกถาวร
  void dispose() {
    _controller.removeListener(_onProductsChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold จัดโครงหน้าจอ โดยให้ ProductListBody เลือกเนื้อหาตามสถานะ
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการสินค้า'),
        actions: [
          // โหลดซ้ำเพื่อทดลองสังเกตการแจ้งเตือนตอนเริ่มและจบการโหลด
          IconButton(
            tooltip: 'โหลดสินค้าใหม่',
            onPressed: _controller.isLoading ? null : _controller.fetchProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ProductListBody(
        isLoading: _controller.isLoading,
        errorMessage: _controller.errorMessage,
        products: _controller.products,
        onRetry: _controller.fetchProducts,
      ),
    );
  }
}
