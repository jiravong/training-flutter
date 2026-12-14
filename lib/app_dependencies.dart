import 'core/network/api_service.dart';
import 'features/login/data/repositories/login_repository_impl.dart';
import 'features/login/domain/repositories/login_repository.dart';
import 'features/product/data/repositories/product_repository_impl.dart';
import 'features/product/domain/repositories/product_repository.dart';

/// รวมจุดสร้าง Repository ที่ใช้ ApiService ตัวเดียวกัน
class AppDependencies {
  AppDependencies(this._api);

  final ApiService _api;

  // สร้างครั้งแรกเมื่อถูกอ่าน แล้วใช้ตัวเดิมในทุกหน้าที่ต้องการ
  late final LoginRepository loginRepository = LoginRepositoryImpl(_api);
  late final ProductRepository productRepository = ProductRepositoryImpl(_api);
}
