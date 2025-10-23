import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_bloc.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_state.dart';
import 'package:pro_sport_store/features/cart/presentation/pages/order_success_page.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool _isLoading = false;
  String _selectedPaymentMethod = 'mastercard';
  void _processPayment() async {
    setState(() { _isLoading = true; });

    // 1. محاكاة عملية دفع تستغرق ثانيتين
    await Future.delayed(const Duration(seconds: 2));

    // 2. التحقق من أن الواجهة لا تزال موجودة
    if (!mounted) return;

    // 3. الانتقال لصفحة نجاح الطلب
    // (استخدام pushReplacement لمنع الرجوع لهذه الصفحة)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const OrderSuccessPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // قراءة حالة السلة لعرض الإجمالي
    final cartState = context.watch<CartBloc>().state;
    // تحديد الألوان بناءً على الثيم
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color;
    final primaryColor = theme.primaryColor;
    final secondaryTextColor = theme.textTheme.bodyMedium?.color ?? (isDark ? Colors.grey[400] : Colors.grey[600]);
    return Scaffold(
      appBar: AppBar(
        title: const Text('الدفع'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'اختر طريقة الدفع',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // --- 1. خيار الماستركارد ---
            InkWell( // جعل الحاوية قابلة للضغط
              onTap: () => setState(() => _selectedPaymentMethod = 'mastercard'),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selectedPaymentMethod == 'mastercard' ? primaryColor : Colors.grey[isDark ? 700 : 300]!, // تغيير لون الحد
                    width: _selectedPaymentMethod == 'mastercard' ? 2 : 1, // تغيير سماكة الحد
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedPaymentMethod == 'mastercard' ? primaryColor.withOpacity(0.05) : cardColor, // تغيير لون الخلفية
                ),
                child: Row(
                  children: [
                    Icon(Icons.credit_card, color: _selectedPaymentMethod == 'mastercard' ? primaryColor : secondaryTextColor, size: 30),
                    const SizedBox(width: 16),
                    Text(
                      'الدفع عبر ماستركارد',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textColor, // استخدام لون النص من الثيم
                      ),
                    ),
                    const Spacer(),
                    // إظهار علامة الصح فقط إذا كان الخيار محدداً
                    if (_selectedPaymentMethod == 'mastercard')
                      Icon(Icons.check_circle, color: primaryColor),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16), // مسافة بين الخيارين

            // --- 2. خيار PayPal ---
            InkWell(
              onTap: () => setState(() => _selectedPaymentMethod = 'paypal'),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selectedPaymentMethod == 'paypal' ? primaryColor : Colors.grey[isDark ? 700 : 300]!,
                    width: _selectedPaymentMethod == 'paypal' ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedPaymentMethod == 'paypal' ? primaryColor.withOpacity(0.05) : cardColor,
                ),
                child: Row(
                  children: [
                    // يمكنك استخدام أيقونة PayPal إذا أضفتها لـ assets
                    Icon(Icons.paypal, color: _selectedPaymentMethod == 'paypal' ? Colors.blue.shade800 : secondaryTextColor, size: 30),
                    const SizedBox(width: 16),
                    Text(
                      'الدفع عبر باي بال',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const Spacer(),
                    if (_selectedPaymentMethod == 'paypal')
                      Icon(Icons.check_circle, color: primaryColor),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32), // مسافة قبل ملخص الطلب

            // --- ملخص الدفع ---
            Text(
              'ملخص الطلب',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container( // إضافة حاوية للملخص
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor, // استخدام لون البطاقة من الثيم
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('الإجمالي:', style: theme.textTheme.titleLarge),
                  Text(
                    // قراءة الإجمالي من CartState
                    '${cartState.totalAmount.toStringAsFixed(2)} ر.س',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: primaryColor, // اللون الأساسي
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(), // لدفع الزر للأسفل

            // --- زر الدفع ---
            _isLoading
                ? const Center(child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0), // إضافة حشو للتحميل
              child: CircularProgressIndicator(),
            ))
                : ElevatedButton(
              onPressed: _processPayment,
              // استخدام الثيم الافتراضي للزر (تم تعريفه في app_theme)
              child: const Text('ادفع الآن'),
            ),
            const SizedBox(height: 16), // مسافة سفلية
          ],
        ),
      ),
    );
  }
}