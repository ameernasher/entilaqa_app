import 'package:equatable/equatable.dart';
import 'package:pro_sport_store/features/store/data/models/product_variant_model.dart'; // <-- استيراد النموذج الجديد

class ProductModel extends Equatable {
  final int id;
  final String name;
  final String description;
  final int categoryId;
  // --- التغييرات هنا ---
  final List<ProductVariantModel> variants; // قائمة الخيارات المتاحة

  // دالة مساعدة للحصول على السعر الافتراضي للعرض في البطاقات
  double get defaultPrice => variants.isNotEmpty ? variants.first.price : 0.0;
  // دالة مساعدة للحصول على الصورة الافتراضية للعرض في البطاقات
  String get defaultImageUrl => variants.isNotEmpty ? variants.first.imageUrl : '';
  // ---------------------

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.variants, // أصبح مطلوبًا
  });

  // دالة لتحويل JSON إلى كائن Dart (النسخة الآمنة)
  // ستحتاج إلى دالة مساعدة لربط Variants لاحقاً في Repository
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'منتج غير مسمى',
      description: json['description'] ?? 'لا يوجد وصف',
      categoryId: json['category_id'] ?? 0,
      // نترك قائمة Variants فارغة هنا، وسنملؤها في Repository
      variants: const [],
    );
  }

  // دالة مساعدة للربط (تستخدم في Repository)
  ProductModel copyWith({
    List<ProductVariantModel>? variants,
  }) {
    return ProductModel(
      id: id,
      name: name,
      description: description,
      categoryId: categoryId,
      variants: variants ?? this.variants,
    );
  }

  @override
  List<Object?> get props => [id, name, description, categoryId, variants];
}