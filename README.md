# Flutter Training · Mini E-Commerce

โปรเจกต์เริ่มต้นสำหรับผู้เรียนที่เขียนโปรแกรมเป็นแล้วและกำลังเรียน Flutter ใช้ `StatefulWidget`, `setState`, `ChangeNotifier`, `Navigator` และ Dio

## เริ่มรัน

```sh
flutter pub get
flutter run
```

เลือกอุปกรณ์ Android, iOS, Web หรือ macOS ที่ตั้งค่าไว้แล้ว แอปเปิดหน้าเข้าสู่ระบบก่อน ใช้บัญชีตัวอย่าง `emilys` และรหัสผ่าน `emilyspass` จาก [DummyJSON](https://dummyjson.com/docs/auth) เมื่อเข้าสู่ระบบสำเร็จจะไปหน้ารายการสินค้า แล้วแตะสินค้าเพื่อเปิดรายละเอียด

บท Login ครอบคลุม `Form` และ validation ใน `login_page.dart`, สถานะส่งฟอร์มใน `login_controller.dart`, และ `POST /auth/login` ใน `login_repository.dart` แอปตรวจ access token จากผลตอบกลับ การเก็บ token และต่ออายุ session เป็นแบบฝึกหัดต่อยอด

## อ่านโค้ดตามลำดับ

1. `main.dart` สร้าง Dio และ API Service แล้วส่งให้ `app_dependencies.dart` ซึ่งรวมจุดสร้าง Repository แต่ละหน้ารับ Repository ผ่าน constructor โดย `ProductRepository` ถูกสร้างครั้งแรกตอนเปิดหน้าสินค้าหลัง Login
2. `product_model.dart` แปลง JSON เป็น Dart object และแปลงราคาเป็น `double`
3. `product_repository.dart` เรียก `GET /products` ผ่าน `api_service.dart`
4. `product_controller.dart` จัดการข้อมูลและสถานะโหลดหรือผิดพลาด แล้วเรียก `notifyListeners()`
5. `product_page.dart` ฟัง Controller และเรียก `setState()` เพื่ออัปเดตหน้าจอ รวมถึงเปิดหน้ารายละเอียดด้วย `Navigator`

## แบบฝึกหัดต่อยอด

| บท | สิ่งที่ให้ผู้เรียนทำ |
| --- | --- |
| 01–04 Setup, Dart, Widgets และ Layout | รันแอป อ่าน JSON mapping และเปลี่ยนรายการจาก `ListView` เป็น `GridView` |
| 05–07 Navigation, Form และ State | ไล่เส้นทางจากหน้ารายการไปหน้ารายละเอียด แล้วอ่านตัวอย่าง Login และสร้าง Cart ที่ปรับจำนวนสินค้าได้ |
| 08–10 API, Local Storage และ Architecture | เพิ่มค้นหาด้วย debounce และ pagination โดยใช้ `limit`/`skip` จากนั้นเชื่อม Profile กับ DummyJSON และฝึกบันทึกข้อมูลตะกร้าในเครื่อง |
| 11–12 Testing และ Build | เพิ่มกรณีทดสอบสถานะว่างและข้อผิดพลาด แล้ว build สำหรับแพลตฟอร์มที่ใช้ในคลาส |

โฟลเดอร์ `lib/features/cart` และ `lib/features/profile` เตรียมไว้สำหรับแบบฝึกหัด

```sh
flutter analyze
flutter test
```
