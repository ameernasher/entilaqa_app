import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/cart/data/models/cart_item_model.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_bloc.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_event.dart';
import 'package:pro_sport_store/features/store/data/models/category_model.dart';
import 'package:pro_sport_store/features/store/data/models/product_model.dart';
import 'package:pro_sport_store/features/store/data/models/product_variant_model.dart'; // <-- استيراد نموذج الخيار
// (استبدل 'pro_sport_store' باسم مشروعك)

class ProductDetailPage extends StatefulWidget {
  final ProductModel product;
  final CategoryModel category;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.category,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  // متغير لتخزين Variant Model الحالي المختار
  late ProductVariantModel _selectedVariant;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();

    // نحدد أول خيار كخيار افتراضي عند فتح الصفحة
    if (widget.product.variants.isNotEmpty) {
      _selectedVariant = widget.product.variants.first;
    } else {
      // يجب ألا يحدث هذا لأننا قمنا بالتصفية في Repository
      throw Exception("Product must have at least one variant.");
    }
  }

  // --- دالة بناء واجهة اختيار المقاس (المعدلة) ---
  Widget _buildSizeSelector(ThemeData theme) {
    // نستخدم الـ variants الموجودة في ProductModel
    final variants = widget.product.variants;

    // إذا كان هناك خيار واحد فقط، لا نعرض المحدد
    if (variants.length <= 1) {
      return const SizedBox.shrink();
    }

    // نحدد اسم المقاس بناءً على الخيار
    final String title = widget.category.name == 'الملابس' ? 'اختر المقاس:' : 'اختر الخيار:';


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12.0,
          runSpacing: 12.0,
          children: variants.map((variant) {
            final isSelected = variant.id == _selectedVariant.id;
            // يجب تعطيل الزر إذا كان المخزون 0
            final isOutOfStock = variant.stockQuantity == 0;

            return ChoiceChip(
              label: Text(
                '${variant.variantName} ${isOutOfStock ? ' (نفدت)' : ''}', // عرض حالة المخزون
              ),
              selected: isSelected,
              onSelected: isOutOfStock ? null : (selected) { // تعطيل عند نفاذ المخزون
                setState(() {
                  _selectedVariant = variant;
                  _quantity = 1; // إعادة تعيين الكمية عند تغيير الخيار
                });
              },
              labelStyle: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : (isOutOfStock ? Colors.grey : Colors.black),
                decoration: isOutOfStock ? TextDecoration.lineThrough : null,
              ),
              selectedColor: theme.primaryColor,
              backgroundColor: isOutOfStock ? Colors.grey[200] : Colors.grey[100],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            );
          }).toList(),
        ),

        // رسالة تحذير المخزون
        if (_selectedVariant.stockQuantity < 5 && _selectedVariant.stockQuantity > 0)
          Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: Text(
              '!المخزون محدود: ${_selectedVariant.stockQuantity} قطعة متبقية',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.red[600]),
            ),
          ),
      ],
    );
  }

  // --- دالة بناء واجهة اختيار الكمية (النسخة الاحترافية) ---
  Widget _buildQuantitySelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الكمية:', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            // زر الناقص
            OutlinedButton(
              onPressed: () {
                if (_quantity > 1) setState(() => _quantity--);
              },
              style: OutlinedButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(12),
                side: BorderSide(color: Colors.grey[400]!),
              ),
              child: const Icon(Icons.remove),
            ),
            // العدد
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                '$_quantity',
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            // زر الزائد
            ElevatedButton(
              onPressed: () {
                // لا يمكن زيادة الكمية عن المخزون
                if (_quantity < _selectedVariant.stockQuantity) {
                  setState(() => _quantity++);
                } else {
                  // إظهار تنبيه إذا وصل للحد الأقصى
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('وصلت إلى الحد الأقصى المتاح من هذا المنتج.'), duration: Duration(seconds: 1)),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(12),
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                elevation: 4,
              ),
              child: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  void _showSuccessSnackBar() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تمت إضافة "${widget.product.name} - ${_selectedVariant.variantName}" للسلة!',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: Colors.green[700],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isProductInStock = _selectedVariant.stockQuantity > 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),

      // --- زر "إضافة للسلة" السفلي الثابت والاحترافي ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey[200]!)),
        ),
        child: ElevatedButton.icon(
          onPressed: isProductInStock ? () { // تعطيل الزر إذا نفد المخزون
            final cartItem = CartItemModel(
              id: _selectedVariant.id, // <-- Variant ID
              productId: widget.product.id, // <-- Product ID
              name: widget.product.name,
              price: _selectedVariant.price, // <-- سعر الخيار
              imageUrl: _selectedVariant.imageUrl, // <-- صورة الخيار
              quantity: _quantity,
              size: _selectedVariant.variantName, // <-- اسم الخيار (المقاس)
            );
            context.read<CartBloc>().add(AddItemToCart(cartItem));
            _showSuccessSnackBar();
          } : null,
          icon: const Icon(Icons.add_shopping_cart_outlined),
          label: Text(isProductInStock ? 'إضافة للسلة' : 'نفدت الكمية'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: theme.primaryColor,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: 18, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),

      // --- الجسم الجديد (القابل للتمرير) ---
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. الصورة (تتغير حسب الخيار المختار)
              Container(
                height: 300,
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey[100],
                ),
                child: Image.network(
                  _selectedVariant.imageUrl, // <-- استخدام صورة الخيار المختار
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                  const Center(child: Icon(Icons.broken_image_outlined, size: 150, color: Colors.grey)),
                ),
              ),
              const SizedBox(height: 24),

              // 2. الاسم
              Text(
                widget.product.name,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),

              // 3. السعر (سعر الخيار المختار)
              Text(
                '${_selectedVariant.price.toStringAsFixed(2)} ر.ي', // <-- سعر الخيار المختار
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // فاصل بصري
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Divider(thickness: 1),
              ),

              // 4. استدعاء الدالة الذكية للمقاس
              _buildSizeSelector(theme),

              const SizedBox(height: 24),

              // 5. استدعاء الدالة الذكية للكمية
              _buildQuantitySelector(theme),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Divider(thickness: 1),
              ),

              // 6. الوصف
              Text(
                'عن المنتج',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                widget.product.description,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[700],
                  fontSize: 16,
                  height: 1.6,
                ),
              ),

              // مسافة إضافية قبل نهاية التمرير
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}