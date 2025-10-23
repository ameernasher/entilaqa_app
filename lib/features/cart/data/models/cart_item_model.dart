import 'package:hive/hive.dart';
// <-- هذا السطر هو الحل
// (استبدل 'pro_sport_store' باسم مشروعك)

part 'cart_item_model.g.dart'; // (سيظهر خطأ أحمر هنا مؤقتاً)

@HiveType(typeId: 0)
class CartItemModel extends HiveObject {

  @HiveField(0)
  final int id; // --- أصبح الآن Variant ID وليس Product ID ---

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final String imageUrl;

  @HiveField(4)
  int quantity;

  // --- 1. الإضافة الجديدة ---
  @HiveField(5) // (مهم: أعطيناه رقم حقل جديد)
  final String size; // نستخدم هذا لـ variantName

  @HiveField(6) // --- حقل جديد لـ Product ID ---
  final int productId;
  // --- نهاية الإضافة ---

  CartItemModel({
    required this.id, // Variant ID
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
    required this.size, // Variant Name
    required this.productId, // Product ID
  });

// (لم نعد بحاجة لدالة fromProduct، سننشئ العنصر يدوياً)
}