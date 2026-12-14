import 'package:flutter/material.dart';

import '../../app_routes.dart';
import '../product/domain/entities/product.dart';
import '../product/domain/repositories/product_repository.dart';
import '../product/presentation/product_price.dart';
import '../product/presentation/widgets/product_image.dart';

/// ตัวอย่างเริ่มต้นที่เก็บสถานะรายการสินค้าไว้ใน State ของหน้า
class ProductSetStatePage extends StatefulWidget {
  const ProductSetStatePage({required this.repository, super.key});

  final ProductRepository repository;

  @override
  State<ProductSetStatePage> createState() => _ProductSetStatePageState();
}

class _ProductSetStatePageState extends State<ProductSetStatePage> {
  // build อ่านสามค่านี้เพื่อเลือกว่าจะแสดงอะไรบนหน้าจอ
  List<Product> _products = const [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // เริ่มโหลดครั้งเดียวเมื่อเข้าหน้า เพราะ build อาจถูกเรียกหลายครั้ง
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    if (_isLoading) return;

    // เปลี่ยนสถานะภายใน setState เพื่อให้ Flutter เรียก build ใหม่
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // รอ API นอก setState เพราะ callback ของ setState ต้องทำงานแบบ synchronous
      final products = await widget.repository.getProducts();

      // ถ้าผู้ใช้ย้อนกลับระหว่างรอ API หน้านี้อาจถูกถอดออกแล้ว
      if (!mounted) return;
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'ไม่สามารถโหลดสินค้าได้';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('รายการสินค้าแบบ setState')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = _errorMessage;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error),
            FilledButton(
              onPressed: _loadProducts,
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    if (_products.isEmpty) {
      return const Center(child: Text('ไม่พบสินค้า'));
    }

    // อ่านข้อมูลจาก State แล้วสร้างแต่ละแถวตามตำแหน่งที่ผู้ใช้เลื่อนดู
    return ListView.builder(
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return ListTile(
          leading: ProductImage(url: product.thumbnail, size: 48),
          title: Text(product.title),
          subtitle: Text(product.formattedPrice),
          onTap: () =>
              Navigator.of(context)
                  .pushNamed<void>(AppRoutes.productDetail, arguments: product),
        );
      },
    );
  }
}
