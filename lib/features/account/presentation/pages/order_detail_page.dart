import 'package:flutter/material.dart';

class OrderDetailPage extends StatelessWidget {
  // استقبال بيانات الطلب الوهمية
  final Map<String, dynamic> orderData;

  const OrderDetailPage({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final secondaryTextColor = isDark ? Colors.grey[400] : Colors.grey[600];
    // استخراج المنتجات والعنوان من البيانات الوهمية
    final List<Map<String, dynamic>> items = (orderData['items'] as List).cast<Map<String, dynamic>>();
    final String address = orderData['address'];


    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الطلب'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- 1. قسم تفاصيل الطلب الأساسية ---
          Card(
            color: cardColor,
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(theme, 'رقم الطلب:', orderData['id'], textColor, secondaryTextColor),
                  _buildDetailRow(theme, 'تاريخ الطلب:', orderData['date'], textColor, secondaryTextColor),
                  _buildDetailRow(theme, 'المبلغ الكلي:', '${orderData['total'].toStringAsFixed(2)} ر.س', textColor, secondaryTextColor, isTotal: true, primaryColor: theme.primaryColor),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // --- 2. قسم المنتجات ---
          Text('المنتجات', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ListView.separated(
            physics: const NeverScrollableScrollPhysics(), // لمنع التمرير المتداخل
            shrinkWrap: true,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset( // استخدام asset للصورة الوهمية
                        item['img'],
                        width: 60, height: 60, fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(width: 60, height: 60, color: Colors.grey[isDark ? 800: 200], child: const Icon(Icons.broken_image_outlined, size: 30)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item['name'], style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: textColor)),
                          const SizedBox(height: 4),
                          Text('الكمية: ${item['qty']}', style: theme.textTheme.bodyMedium?.copyWith(color: secondaryTextColor)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('${(item['price'] as double).toStringAsFixed(2)} ر.س', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: textColor)),
                  ],
                ),
              );
            },
            separatorBuilder: (context, index) => const Divider(),
          ),
          const SizedBox(height: 20),

          // --- 3. قسم عنوان الشحن ---
          Text('عنوان الشحن', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                address,
                style: theme.textTheme.bodyLarge?.copyWith(color: textColor, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- دالة مساعدة لعرض تفاصيل الطلب (مع معالجة Null Safety) ---
  Widget _buildDetailRow(ThemeData theme, String label, String value, Color? textColor, Color? secondaryTextColor, {bool isTotal = false, Color? primaryColor}) {
    // --- 1. إضافة ألوان افتراضية ---
    final Color defaultTextColor = theme.brightness == Brightness.dark ? Colors
        .white : Colors.black;
    final Color defaultSecondaryColor = Colors.grey;
    final Color defaultPrimaryColor = theme
        .primaryColor; // primaryColor is usually non-null
    // --- نهاية الإضافة ---

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            // --- 2. استخدام ?? لتوفير قيمة افتراضية ---
            style: theme.textTheme.bodyLarge?.copyWith(
                color: secondaryTextColor ?? defaultSecondaryColor),
          ),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              // --- 3. استخدام ?? لتوفير قيمة افتراضية ---
              color: isTotal
                  ? (primaryColor ?? defaultPrimaryColor)
                  : (textColor ?? defaultTextColor),
            ),
          ),
        ],
      ),
    );
  } }