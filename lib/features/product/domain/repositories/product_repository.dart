import '../entities/product.dart';

/// สัญญาการอ่านรายการสินค้า ใช้ได้กับแหล่งข้อมูลหลายแบบ
abstract interface class ProductRepository {
  Future<List<Product>> getProducts();
}
