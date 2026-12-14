import '../domain/entities/product.dart';

/// จัดรูปแบบราคาเป็นดอลลาร์และทศนิยมสองตำแหน่งสำหรับแสดงบนหน้าจอ
extension ProductPrice on Product {
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}
