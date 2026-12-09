import 'package:flutter/material.dart';

/// วิดเจ็ตแสดงรูปจาก URL ใช้ซ้ำได้ทั้งในรายการและหน้ารายละเอียด
class ProductImage extends StatelessWidget {
  const ProductImage({required this.url, required this.size, super.key});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    // โหลดรูปจากเครือข่ายและจองพื้นที่ตามขนาดที่หน้าจอกำหนด
    return Image.network(
      url,
      width: size,
      height: size,
      // ย่อหรือขยายรูปให้พอดีกรอบโดยคงสัดส่วนเดิม
      fit: BoxFit.contain,
      // แสดงไอคอนแทนรูปเมื่อโหลดไม่ได้
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.image_not_supported_outlined, size: size),
    );
  }
}
