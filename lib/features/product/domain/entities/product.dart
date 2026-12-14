/// ตัวแทนข้อมูลสินค้าแต่ละชิ้นที่ส่วนแสดงผลนำไปใช้ได้โดยตรง
class Product {
  // named parameters ระบุชื่อข้อมูลแต่ละค่า และ required บังคับให้ส่งครบ
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.thumbnail,
    required this.description,
  });

  // final กำหนดให้แต่ละฟิลด์มีค่าเดิมหลังจากสร้างโมเดล
  final int id;
  final String title;
  final double price;
  final String thumbnail;
  final String description;
}
