import 'package:flutter/foundation.dart';

import '../product/product_model.dart';
import '../product/product_repository.dart';

/// เก็บสถานะรายการสินค้าและแจ้งหน้าจอเมื่อสถานะเปลี่ยนผ่าน ChangeNotifier
class ProductController extends ChangeNotifier {
  // รับ repository ผ่าน constructor และให้ repository รับผิดชอบการดึงข้อมูล
  ProductController(this._repository);

  final ProductRepository _repository;
  // จำว่า Controller ถูก dispose แล้วหรือยัง เผื่อ API ตอบกลับหลังปิดหน้า
  bool _disposed = false;

  // เริ่มด้วยรายการว่าง ไม่มีงานโหลด และไม่มีข้อความผิดพลาด
  List<ProductModel> _products = const [];
  bool _isLoading = false;
  String? _errorMessage;

  // เปิดให้หน้าจออ่านสถานะ โดยการเปลี่ยนค่าทำผ่าน Controller
  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProducts() async {
    // กันการเรียกซ้ำระหว่างโหลด และข้ามคำสั่งถ้า Controller ถูกปิดแล้ว
    if (_isLoading || _disposed) return;

    // เริ่มโหลดและล้างข้อผิดพลาดจากครั้งก่อน จากนั้นแจ้งหน้าจอให้แสดงสถานะโหลด
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // จุดทดลอง 1: แจ้งว่าเริ่มโหลด

    try {
      // เก็บผลเป็นรายการที่แก้ไขไม่ได้ เพื่อควบคุมการเปลี่ยนข้อมูลจากจุดเดียว
      _products = List.unmodifiable(await _repository.getProducts());
    } catch (_) {
      // ถ้าโหลดหรือแปลงข้อมูลไม่ได้ ให้หน้าจอแสดงข้อความที่ผู้เรียนทดลองกดโหลดซ้ำได้
      _errorMessage = 'ไม่สามารถโหลดสินค้าได้';
    } finally {
      // finally ทำงานทั้งเมื่อโหลดสำเร็จและเมื่อเกิดข้อผิดพลาด
      _isLoading = false;
      // แจ้งผลเฉพาะเมื่อ Controller ยังใช้งานอยู่
      if (!_disposed) {
        notifyListeners(); // จุดทดลอง 2: แจ้งผลหลังโหลดเสร็จ
      }
    }
  }

  @override
  // บันทึกสถานะก่อนให้ ChangeNotifier จัดการ listener ที่เหลือ
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
