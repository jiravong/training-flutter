# Flutter Training · Mini E-Commerce

โปรเจกต์เริ่มต้นสำหรับผู้เรียนที่เขียนโปรแกรมเป็นแล้วและกำลังเรียน Flutter ใช้ `StatefulWidget`, `setState`, `ChangeNotifier`, `Navigator` และ Dio

## เริ่มรัน

```sh
flutter pub get
flutter run
```

เลือกอุปกรณ์ Android, iOS, Web หรือ macOS ที่ตั้งค่าไว้แล้ว แอปเปิดหน้าเข้าสู่ระบบก่อน ใช้บัญชีตัวอย่าง `emilys` และรหัสผ่าน `emilyspass` จาก [DummyJSON](https://dummyjson.com/docs/auth) เมื่อเข้าสู่ระบบสำเร็จจะไปหน้า Home เพื่อเลือกบทเรียน **Product · setState**, **Product · notifyListeners** หรือ **Product · ListenableBuilder** ทุกบทเปิดรายละเอียดสินค้าได้จากรายการ

บท Login ครอบคลุม `Form` และ validation ใน `login_page.dart`, สถานะส่งฟอร์มใน `login_controller.dart`, และ `POST /auth/login` ใน `login_repository_impl.dart` แอปตรวจ access token จากผลตอบกลับ การเก็บ token และต่ออายุ session เป็นแบบฝึกหัดต่อยอด

## บทเรียน routes และ initialRoute

เปิด `lib/main.dart` เพื่อดู `initialRoute: AppRoutes.login` แล้วตามไปที่ `lib/app_pages.dart` เพื่อดูว่าชื่อนี้เปิดหน้าไหน ส่วน `lib/app_routes.dart` เก็บชื่อ route ไว้ที่เดียว

| ชื่อ route | หน้าที่เปิด |
| --- | --- |
| `/` | Login |
| `/home` | หน้าเลือกบทเรียน |
| `/products-set-state` | รายการสินค้าแบบ `setState` |
| `/products-notify-listeners` | รายการสินค้าแบบ `ChangeNotifier` |
| `/products-listenable-builder` | รายการสินค้าแบบ `ListenableBuilder` |
| `/product-detail` | รายละเอียดสินค้าที่ส่งมาทาง `arguments` |

- เมื่อ Login สำเร็จ `pushReplacementNamed(AppRoutes.home)` แทนหน้า Login ด้วย Home
- เมื่อกดเลือกบทเรียน `pushNamed(...)` เปิดบทเรียนทับ Home จึงกดย้อนกลับมาเลือกอีกบทได้

ให้ลองกดย้อนกลับจากหน้าสินค้า แล้วถามว่าทำไมกลับถึง Home แต่กดย้อนกลับจาก Home ไม่กลับไป Login

## ทดลอง dispose ในหน้า Login

1. ตั้ง breakpoint ใน `LoginPage.dispose()` และ `LoginController.dispose()` แล้ว Login สำเร็จ จะเห็นว่า Flutter ถอดหน้า Login หลังเปลี่ยนหน้า จากนั้นหน้าถอด listener และปิด Controller ที่ตัวเองสร้างไว้
2. คอมเมนต์เฉพาะ `_controller.dispose();` ใน `LoginPage` แล้ว Hot Restart และ Login ใหม่ หน้าอาจไปต่อได้ตามเดิม เพราะ `removeListener(_onChanged)` ยังทำงาน แต่ breakpoint ใน `LoginController.dispose()` จะไม่ถูกเรียก และ Controller จะยังไม่ได้ตั้ง `_disposed = true`
3. คืนบรรทัด `_controller.dispose();` หลังทดลอง แล้วเปิด `finally` ใน `LoginController.login()` ให้ดูว่าถ้าคำขอตอบกลับหลังปิด Controller เงื่อนไข `!_disposed` จะกันการเรียก `notifyListeners()` ส่วน `mounted` ในหน้าช่วยกันการใช้ `context` หลังปิดหน้า

ถ้าข้ามทั้งการถอด listener และการปิด Controller แล้วคำขอตอบกลับหลังหน้าถูกถอด callback เดิมอาจเรียก `setState()` บนหน้าที่ปิดไปแล้ว ทำให้เจอ `setState() called after dispose()` ถ้า Controller ยังถูกอ้างอิงอยู่ listener ที่ค้างอาจทำให้ State ของหน้าถูกเก็บไว้ด้วย การข้าม `dispose()` อย่างเดียวจึงไม่ทำให้เกิดอาการเดียวกันทุกครั้ง

## บทเริ่มต้น setState

หลัง Login กด **Product · setState** บนหน้า Home แล้วเปิดไฟล์ `lib/features/product_set_state/product_set_state_page.dart` ประกอบ เริ่มจากดูว่า `build` อ่านสถานะอะไร จากนั้นไล่ `initState` → `_loadProducts` → `setState` ให้ผู้เรียนลองสังเกตหน้าจอตอนโหลด สำเร็จ และโหลดไม่สำเร็จ แล้วกดย้อนกลับไปหน้า Home เพื่อเลือก **Product · notifyListeners**

## ทดลอง notifyListeners

หน้าแบบ `setState` อยู่ใน `lib/features/product_set_state/` ส่วนหน้าและ Controller แบบ `ChangeNotifier` อยู่ใน `lib/features/product_notify_listeners/` ทั้งสองหน้าใช้สัญญา `ProductRepository` และ Entity `Product` จาก `lib/features/product/domain/` ร่วมกัน

ในหน้าแบบ Controller ให้ไล่จาก `fetchProducts()` → `notifyListeners()` → callback ที่ลงทะเบียนด้วย `addListener()` → `setState()` → `build()` ส่วนหน้าแรกของบทเรียนเก็บสถานะไว้ในหน้าและเรียก `setState()` ได้โดยตรง

เปิด `lib/features/product_notify_listeners/product_controller.dart` แล้วทดลองทีละแถว คืนคอมเมนต์ให้เหมือนเดิมก่อนเริ่มแถวถัดไป หลังแก้ให้ใช้ Hot Restart และ Login ใหม่เพื่อเริ่มจากสถานะเดิม

| ทดลอง | สิ่งที่เห็น |
| --- | --- |
| เปิดทั้งสองจุด | ตอนเข้าและกดโหลดสินค้าใหม่ หน้าจอแสดงสถานะโหลดระหว่างรอ แล้วแสดงผลเมื่อ API ตอบกลับ |
| คอมเมนต์จุด 1 เท่านั้น | เข้าใหม่ครั้งแรกอาจยังเห็นตัวโหลด เพราะเฟรมแรกอ่านสถานะที่ตั้งไว้ใน `initState` ให้กด **โหลดสินค้าใหม่** หลังรายการขึ้นแล้ว คราวนี้รายการเดิมค้างระหว่างรอและอัปเดตเมื่อโหลดเสร็จ |
| คอมเมนต์จุด 2 เท่านั้น | หน้าจออาจค้างที่ตัวโหลด แม้ API ตอบแล้วและ Controller ตั้ง `_isLoading = false` เพราะหน้าจอไม่ได้รับสัญญาณให้ rebuild |
| คอมเมนต์ทั้งสองจุด | API ยังทำงานและข้อมูลใน Controller ยังเปลี่ยน แต่ listener ของหน้าไม่ได้ถูกเรียกจากการโหลด |

ลองตั้ง breakpoint หลัง `_isLoading = false` เพื่อดูว่า Controller มีผลลัพธ์แล้ว ก่อนคืน `notifyListeners()` ทั้งสองจุดและรันใหม่

## บทเรียน ListenableBuilder

กด **Product · ListenableBuilder** จาก Home แล้วเปิด `lib/features/product_listenable_builder/product_listenable_builder_page.dart` ทั้งบทนี้และบท `notifyListeners` ใช้คลาส `ProductController` เดียวกัน แต่สร้าง Controller ประจำหน้าของตัวเอง

เมื่อ Controller เรียก `notifyListeners()` ตัว `ListenableBuilder` จะเรียก `builder` เพื่ออัปเดตส่วนรายการสินค้า ส่วนหน้าเป็นเจ้าของ Controller จึงยังเรียก `dispose()` ให้เมื่อปิดหน้า

## อ่านโค้ดตามลำดับ

1. `main.dart` สร้าง Dio และ API Service แล้วให้ `AppDependencies` สร้าง Repository ที่ใช้ API Service ตัวเดียวกัน จากนั้น `AppPages` ประกอบตาราง routes ให้ `TrainingApp`
2. `features/product/domain/` มี Entity `Product`, สัญญา `ProductRepository`
3. `features/product/data/` มี `ProductRepositoryImpl` ที่เรียก `GET /products` และแปลง JSON เป็น Entity
4. `product_set_state` เก็บสถานะในหน้า ส่วน `product_notify_listeners` เก็บสถานะใน Controller ทั้งสองแบบเรียก `ProductRepository.getProducts()`
5. `features/login/` แยก `domain`, `data` และ `presentation` เช่นกัน โดย LoginController เรียก `LoginRepository.login()` และแสดงข้อความตาม `LoginFailure`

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
