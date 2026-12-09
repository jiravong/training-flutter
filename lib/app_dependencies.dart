import 'core/network/api_service.dart';
import 'features/login/login_repository.dart';
import 'features/product/product_repository.dart';

/// รวมจุดสร้าง Repository ที่ใช้ ApiService ตัวเดียวกัน
class AppDependencies {
  AppDependencies(this._api);

  final ApiService _api;

  // late final สร้างเมื่ออ่านครั้งแรก และใช้ตัวเดิมเมื่ออ่านอีกครั้ง
  late final loginRepository = LoginRepository(_api);
  late final productRepository = ProductRepository(_api);
}
