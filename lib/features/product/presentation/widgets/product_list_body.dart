import 'package:flutter/material.dart';

import '../../../../app_routes.dart';
import '../../domain/entities/product.dart';
import '../product_price.dart';
import 'product_image.dart';

/// แสดงสถานะรายการสินค้าจากค่าที่หน้าส่งมา
class ProductListBody extends StatelessWidget {
  const ProductListBody({
    required this.isLoading,
    required this.errorMessage,
    required this.products,
    required this.onRetry,
    super.key,
  });

  final bool isLoading;
  final String? errorMessage;
  final List<Product> products;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    // ระหว่างรอข้อมูลให้แสดงตัวบอกสถานะโหลด
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // เมื่อมีข้อผิดพลาด ให้แสดงข้อความและปุ่มเรียกเมธอดโหลดเดิมอีกครั้ง
    final error = errorMessage;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error),
            FilledButton(onPressed: onRetry, child: const Text('ลองอีกครั้ง')),
          ],
        ),
      );
    }

    // เมื่อโหลดสำเร็จแต่ไม่มีสินค้า ให้แสดงข้อความสำหรับรายการว่าง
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
