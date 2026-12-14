import 'package:flutter/material.dart';

import '../../../app_routes.dart';
import 'login_controller.dart';
import '../domain/repositories/login_repository.dart';

/// แสดงฟอร์มและเปลี่ยนหน้าเมื่อ Controller ยืนยันว่าเข้าสู่ระบบสำเร็จ
class LoginPage extends StatefulWidget {
  const LoginPage({required this.repository, super.key});

  final LoginRepository repository;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  //   - Username: emilys
  // - Password: emilyspass
  // ใช้ key เข้าถึง FormState เพื่อสั่งตรวจทุกช่องพร้อมกัน
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController(text: 'emilys');
  final _password = TextEditingController(text: 'emilyspass');
  late final LoginController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LoginController(widget.repository)..addListener(_onChanged);
  }

  void _onChanged() {
    // Controller เปลี่ยนข้อมูลแล้ว ส่วน setState ขอให้ Flutter สร้างหน้าจอใหม่
    setState(() {});
  }

  Future<void> _submit() async {
    if (_controller.isLoading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final success = await _controller.login(
      username: _username.text.trim(),
      password: _password.text,
    );

    // หลัง await หน้านี้อาจถูกปิดไปแล้ว จึงตรวจ mounted ก่อนใช้ context
    if (!mounted || !success) return;

    // แทนหน้า Login ด้วยหน้า Home เพื่อให้กดย้อนกลับแล้วไม่เจอฟอร์มเดิม
    Navigator.of(context).pushReplacementNamed<void, void>(AppRoutes.home);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }
  // | เมธอด | เรียกเมื่อไหร่ | ใช้ทำอะไร |
  // |---|---|---|
  // | `initState()` | ครั้งเดียวต่อ `State` เมื่อเริ่มใช้งาน | สร้าง Controller, เพิ่ม listener หรือเริ่มโหลดข้อมูล |
  // | `didChangeDependencies()` | หลัง `initState()` และเมื่อข้อมูลที่หน้าอ่านจาก Widget ชั้นบนเปลี่ยน | ทำงานที่ต้องอ่านค่าจาก `context` เช่น `Theme.of(context)` หรือ `Localizations.of(...)` |
  // | `build()` | ครั้งแรกและทุกครั้งที่ Flutter ต้องสร้าง UI ใหม่ เช่น หลัง `setState()` | อ่านสถานะปัจจุบันแล้วคืน Widget |
  // | `didUpdateWidget(oldWidget)` | เมื่อ Widget แม่ส่ง config ใหม่มา แต่ Flutter ยังใช้ `State` ตัวเดิม | เทียบค่าเก่ากับค่าใหม่ เช่น ถ้า `productId` เปลี่ยน ให้โหลดสินค้าชิ้นใหม่ |
  // | `deactivate()` | เมื่อ `State` ถูกถอดออกจากตำแหน่งเดิมในต้นไม้ Widget | จัดการสิ่งที่ผูกกับตำแหน่งเดิม เพราะ Flutter อาจนำ `State` กลับไปใส่อีก |
  // | `activate()` | เมื่อนำ `State` ที่เพิ่งถูกถอดกลับเข้าไปในต้นไม้ Widget | เชื่อมสิ่งที่ต้องใช้กับตำแหน่งใหม่อีกครั้ง |
  // | `dispose()` | เมื่อ Flutter ถอด `State` ออกถาวร | ถอด listener และปิด Controller, Timer หรือ Subscription ที่หน้านั้นเป็นเจ้าของ |

  @override
  Widget build(BuildContext context) {
    final isLoading = _controller.isLoading;
    final error = _controller.errorMessage;

    return Scaffold(
      appBar: AppBar(title: const Text('เข้าสู่ระบบ')),
      body: SafeArea(
        // ให้เลื่อนฟอร์มได้เมื่อแป้นพิมพ์บังพื้นที่ และจำกัดความกว้างบนจอใหญ่
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _username,
                      enabled: !isLoading,
                      decoration: const InputDecoration(
                        labelText: 'ชื่อผู้ใช้',
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'กรุณากรอกชื่อผู้ใช้'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      enabled: !isLoading,
                      decoration: const InputDecoration(labelText: 'รหัสผ่าน'),
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: (value) => value == null || value.isEmpty
                          ? 'กรุณากรอกรหัสผ่าน'
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 24),
                    // แสดงข้อผิดพลาดจาก API แยกจากข้อผิดพลาดของแต่ละช่อง
                    if (error != null)
                      Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton(
                      onPressed: isLoading ? null : _submit,
                      child: Text(
                        isLoading ? 'กำลังเข้าสู่ระบบ…' : 'เข้าสู่ระบบ',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
