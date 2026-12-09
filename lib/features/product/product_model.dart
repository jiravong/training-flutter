/// ตัวแทนข้อมูลสินค้าแต่ละชิ้นที่ส่วนแสดงผลนำไปใช้ได้โดยตรง
class ProductModel {
  // named parameters ระบุชื่อข้อมูลแต่ละค่า และ required บังคับให้ส่งครบ
  const ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.thumbnail,
    required this.description,
  });

  /// สร้างโมเดลจาก JSON โดยแปลงแต่ละฟิลด์เป็นชนิดที่แอปใช้
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      title: json['title'] as String,
      // ใช้ num เพื่อรองรับทั้งจำนวนเต็มและทศนิยม แล้วแปลงเป็น double
      price: (json['price'] as num).toDouble(),
      thumbnail: json['thumbnail'] as String,
      description: json['description'] as String,
    );
  }

  // final กำหนดให้แต่ละฟิลด์มีค่าเดิมหลังจากสร้างโมเดล
  final int id;
  final String title;
  final double price;
  final String thumbnail;
  final String description;

  /// จัดรูปแบบราคาให้มีเครื่องหมายดอลลาร์และทศนิยมสองตำแหน่ง
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}
