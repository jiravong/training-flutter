import 'package:flutter/material.dart';

import '../domain/entities/product.dart';
import 'product_price.dart';
import 'widgets/product_image.dart';

/// แสดงรายละเอียดจากโมเดลที่ได้รับเมื่อเปิดหน้า จึงใช้ StatelessWidget
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({required this.product, super.key});

  final Product? product;

  @override
  Widget build(BuildContext context) {
    final product = this.product;

    return Scaffold(
      appBar: AppBar(title: const Text('รายละเอียดสินค้า')),
      body: product == null
          ? const Center(child: Text('ไม่พบข้อมูลสินค้า'))
          : _buildDetails(context, product),
    );
  }

  Widget _buildDetails(BuildContext context, Product product) {
    final textTheme = Theme.of(context).textTheme;

    // ให้ผู้ใช้เลื่อนอ่านได้เมื่อรูปภาพและข้อความยาวเกินหน้าจอ
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(child: ProductImage(url: product.thumbnail, size: 220)),
        const SizedBox(height: 24),
        Text(product.title, style: textTheme.headlineSmall),
        Text(product.formattedPrice, style: textTheme.titleLarge),
        const SizedBox(height: 16),
        Text(product.description),
      ],
    );
  }
}
