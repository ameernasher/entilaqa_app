import 'package:flutter/material.dart';
import 'package:pro_sport_store/features/account/presentation/pages/order_detail_page.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

// --- بيانات وهمية (Dummy Data) ---
final List<Map<String, dynamic>> dummyOrders = [
  {
    'id': '#1234567890', 'date': '15 يوليو 2024', 'total': 150.0, 'status': 'تم التوصيل',
    'items': [ {'name': 'حذاء رياضي من نايك', 'qty': 1, 'price': 100.0, 'img': 'assets/images/placeholder.png'}, {'name': 'قميص رياضي من بوما', 'qty': 1, 'price': 50.0, 'img': 'assets/images/placeholder.png'} ],
    'address': '123 شارع السلامة، حي الملز الرياضي، المملكة العربية السعودية'
  },
  {
    'id': '#9876543210', 'date': '22 مايو 2024', 'total': 150.0, 'status': 'تم الشحن',
    'items': [ {'name': 'حذاء بوما الرياضي', 'qty': 1, 'price': 150.0, 'img': 'assets/images/placeholder.png'} ],
    'address': '456 شارع التحلية، جدة'
  },
  {
    'id': '#1122334455', 'date': '05 أبريل 2024', 'total': 90.0, 'status': 'تم التوصيل',
    'items': [ {'name': 'شورت رياضي أديداس', 'qty': 2, 'price': 45.0, 'img': 'assets/images/placeholder.png'} ],
    'address': '789 شارع الملك فهد، الدمام'
  },
  {
    'id': '#6677889900', 'date': '10 مارس 2024', 'total': 200.0, 'status': 'تم التوصيل',
    'items': [ {'name': 'كرة قدم احترافية', 'qty': 1, 'price': 200.0, 'img': 'assets/images/placeholder.png'} ],
    'address': '101 شارع الأمير سلطان، الرياض'
  },
];
// --- نهاية البيانات الوهمية ---

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  // --- دالة مساعدة لتحديد لون الحالة ---
  Color _getStatusColor(String status, ThemeData theme) {
    switch (status) {
      case 'تم التوصيل': return Colors.green.shade600;
      case 'تم الشحن': return Colors.blue.shade600;
      case 'قيد المعالجة': return Colors.orange.shade600;
      default: return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل الطلبات'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: dummyOrders.length,
        itemBuilder: (context, index) {
          final order = dummyOrders[index];
          final statusColor = _getStatusColor(order['status'], theme);

          return Card(
            color: cardColor,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 1,
            child: InkWell( // لجعل البطاقة قابلة للضغط
              onTap: () {
                // الانتقال لصفحة تفاصيل الطلب مع تمرير بيانات الطلب
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => OrderDetailPage(orderData: order)),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order['id'],
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: textColor),
                        ),
                        Text(
                          '${order['total'].toStringAsFixed(2)} ر.س',
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order['date'],
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[isDark ? 400 : 600]),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            order['status'],
                            style: theme.textTheme.bodySmall?.copyWith(color: statusColor, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}