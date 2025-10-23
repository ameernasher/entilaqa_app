import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/cart/data/models/cart_item_model.dart'; // <-- تأكد من استيراد النموذج
import 'package:pro_sport_store/features/cart/logic/bloc/cart_bloc.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_event.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_state.dart';
import 'package:pro_sport_store/features/cart/presentation/pages/shipping_address_page.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // تحديد الألوان بناءً على الثيم (للتصميم الداكن)
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.grey[100];
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final secondaryTextColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final buttonBgColor = isDark ? Colors.grey[800] : Colors.grey[200];
    final buttonFgColor = isDark ? Colors.white70 : Colors.black87;


    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('سلة التسوق'),
        backgroundColor: cardColor,
        elevation: 0.5,
        // (اختياري) إضافة زر لتفريغ السلة
        actions: [
          BlocBuilder<CartBloc, CartState>( // زر يظهر فقط إذا لم تكن السلة فارغة
            builder: (context, state) {
              if (state.items.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  tooltip: 'تفريغ السلة',
                  onPressed: () {
                    // تأكيد قبل الحذف
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('تأكيد'),
                        content: const Text('هل أنت متأكد من رغبتك في تفريغ السلة؟'),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إلغاء')),
                          TextButton(
                            onPressed: () {
                              context.read<CartBloc>().add(ClearCart());
                              Navigator.of(ctx).pop();
                            },
                            child: const Text('تفريغ', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          )
        ],
      ),

      // --- الجسم الجديد ---
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state.status == CartStatus.loading || state.status == CartStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == CartStatus.loaded && state.items.isEmpty) {
            return Center(
              child: Text(
                'سلة المشتريات فارغة.',
                style: TextStyle(fontSize: 18, color: secondaryTextColor),
              ),
            );
          }
          if (state.status == CartStatus.loaded) {
            return Column(
              children: [
                // --- 1. قائمة المنتجات (بتصميم جديد) ---
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      final itemKey = item.key as String; // الحصول على مفتاح Hive

                      return Container( // استخدام Container بدلاً من Card للتصميم الدقيق
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            // الصورة
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.imageUrl,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(width: 70, height: 70, color: Colors.grey[isDark ? 800: 200], child: const Icon(Icons.broken_image_outlined, size: 30)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // التفاصيل (الاسم، المقاس، السعر)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: textColor),
                                    maxLines: 1, overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  // عرض المقاس (إذا كان موجوداً)
                                  if (item.size.isNotEmpty)
                                    Text(
                                      'مقاس: ${item.size}',
                                      style: theme.textTheme.bodyMedium?.copyWith(color: secondaryTextColor),
                                    ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${item.price.toStringAsFixed(2)} ر.س', // ريال سعودي كمثال
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: theme.primaryColor, // اللون الأزرق في الصورة
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // أزرار الكمية والحذف
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // زر الحذف
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                  onPressed: () {
                                    context.read<CartBloc>().add(RemoveItemFromCart(itemKey));
                                  },
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                ),
                                const SizedBox(height: 8),
                                // أزرار الكمية
                                Container(
                                  decoration: BoxDecoration(
                                    color: buttonBgColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        onPressed: () => context.read<CartBloc>().add(DecreaseItemQuantity(itemKey)),
                                        icon: const Icon(Icons.remove),
                                        color: buttonFgColor, iconSize: 16, visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6), constraints: const BoxConstraints(),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                        child: Text('${item.quantity}', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: textColor)),
                                      ),
                                      IconButton(
                                        onPressed: () => context.read<CartBloc>().add(IncreaseItemQuantity(itemKey)),
                                        icon: const Icon(Icons.add),
                                        color: buttonFgColor, iconSize: 16, visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6), constraints: const BoxConstraints(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // --- 2. الإجمالي وزر الدفع (بتصميم جديد) ---
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                  decoration: BoxDecoration(
                    color: cardColor, // نفس لون البطاقات
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)), // حواف علوية دائرية
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(isDark ? 50 : 26),
                        blurRadius: 15,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // يمكنك إضافة "المجموع الفرعي" و "رسوم الشحن" هنا إذا أردت
                      // ...
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('المجموع الإجمالي:', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: textColor)),
                          Text(
                            '${state.totalAmount.toStringAsFixed(2)} ر.س',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.primaryColor, // اللون الأزرق
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ShippingAddressPage()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor, // اللون الأزرق
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: const TextStyle(fontSize: 18, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
                        ),
                        child: const Text('إتمام الشراء'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          return Center(
            child: Text(
              'حدث خطأ في تحميل السلة: ${state.errorMessage}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        },
      ),
    );
  }
}