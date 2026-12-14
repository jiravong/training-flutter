import 'package:flutter/material.dart';

import '../../app_routes.dart';
import 'product_controller.dart';
import '../product/domain/repositories/product_repository.dart';
import '../product/presentation/product_price.dart';
import '../product/presentation/widgets/product_image.dart';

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
    // Scaffold จัดโครงหน้าจอ โดยให้ _buildBody เลือกเนื้อหาตามสถานะ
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
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // ระหว่างรอข้อมูลให้แสดงตัวบอกสถานะโหลด
    if (_controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // เมื่อมีข้อผิดพลาด ให้แสดงข้อความและปุ่มเรียกเมธอดโหลดเดิมอีกครั้ง
    final error = _controller.errorMessage;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error),
            FilledButton(
              onPressed: _controller.fetchProducts,
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    // เมื่อโหลดสำเร็จแต่ไม่มีสินค้า ให้แสดงข้อความสำหรับรายการว่าง
    final products = _controller.products;
    if (products.isEmpty) {
      return const Center(child: Text('ไม่พบสินค้า'));
    }

    // สร้างวิดเจ็ตของแต่ละรายการตามที่ต้องใช้ระหว่างเลื่อนดู
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ListTile(
          leading: ProductImage(url: product.thumbnail, size: 48),
          title: Text(product.title),
          subtitle: Text(product.formattedPrice),
          trailing: const Icon(Icons.chevron_right),
          // เปิด route รายละเอียดและส่งสินค้าที่เลือกผ่าน arguments
          onTap: () =>
              Navigator.of(context)
                  .pushNamed(AppRoutes.productDetail, arguments: product),
        );
      },
    );
  }
}
