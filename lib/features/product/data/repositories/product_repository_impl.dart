import '../../../../core/network/api_service.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

/// ดึงข้อมูลสินค้าและแปลงผลจาก API เป็นProduct ให้ชั้น Domain ใช้
class ProductRepositoryImpl implements ProductRepository {
  // รับ ApiService ผ่าน constructor เพื่อให้ผู้เรียกเป็นคนเลือกแหล่งข้อมูล HTTP
  ProductRepositoryImpl(this._api);

  final ApiService _api;

  @override
  Future<List<Product>> getProducts() async {
    // ผลตอบกลับเป็น JSON object ที่มีรายการสินค้าอยู่ในคีย์ products
    final response = await _api.get('/products');
    final products = response['products'] as List<dynamic>;
    // map แปลง JSON ทีละรายการ แล้วสร้าง List ที่เพิ่มหรือลดจำนวนสมาชิกไม่ได้
    return products
        .map((item) => _fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Product _fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      // ราคาใน JSON อาจเป็นจำนวนเต็มหรือทศนิยม จึงรับเป็น num ก่อน
      price: (json['price'] as num).toDouble(),
      thumbnail: json['thumbnail'] as String,
      description: json['description'] as String,
    );
  }
}
