import 'package:flutter/material.dart';

import 'product_model.dart';
import 'widgets/product_image.dart';

/// แสดงรายละเอียดจากโมเดลที่ได้รับเมื่อเปิดหน้า จึงใช้ StatelessWidget
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({required this.product, super.key});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    // ใช้รูปแบบตัวอักษรจากธีมของแอปผ่าน BuildContext
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('รายละเอียดสินค้า')),
      // ให้ผู้ใช้เลื่อนอ่านได้เมื่อรูปภาพและข้อความยาวเกินหน้าจอ
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: ProductImage(url: product.thumbnail, size: 220)),
          const SizedBox(height: 24),
          Text(product.title, style: textTheme.headlineSmall),
          Text(product.formattedPrice, style: textTheme.titleLarge),
          const SizedBox(height: 16),
          Text(product.description),
        ],
      ),
    );
  }
}
