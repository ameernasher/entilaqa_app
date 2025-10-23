import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pro_sport_store/features/store/data/models/category_model.dart';
import 'package:pro_sport_store/features/store/data/models/product_model.dart';
import 'package:pro_sport_store/features/store/data/models/product_variant_model.dart'; // <-- استيراد النموذج الجديد
// (استبدل 'pro_sport_store' باسم مشروعك)

class StoreRepository {
  final _client = Supabase.instance.client;

  // 1. دالة جلب كل الأقسام (لا تغيير)
  Future<List<CategoryModel>> fetchCategories() async {
    try {
      final response = await _client.from('categories').select();
      final categories = (response as List)
          .map((json) => CategoryModel.fromJson(json))
          .toList();
      return categories;
    } catch (e) {
      throw Exception('فشل جلب الأقسام: $e');
    }
  }

  // 2. دالة جلب المنتجات لقسم معين (تم التعديل)
  Future<List<ProductModel>> fetchProductsByCategory(int categoryId) async {
    try {
      // 1. جلب المنتجات الأساسية
      final productsResponse = await _client
          .from('products')
          .select()
          .eq('category_id', categoryId);

      List<ProductModel> products = (productsResponse as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();

      // إذا لم تكن هناك منتجات، نعود بقائمة فارغة
      if (products.isEmpty) {
        return [];
      }

      // 2. جلب جميع الخيارات (Variants) المتعلقة بهذه المنتجات
      final productIds = products.map((p) => p.id).toList();
      final variantsResponse = await _client
          .from('product_variants')
          .select()
          .inFilter('product_id', productIds); // فلترة الخيارات حسب IDs المنتجات

      // تحويل استجابة الخيارات إلى قائمة
      final List<ProductVariantModel> variants = (variantsResponse as List)
          .map((json) => ProductVariantModel.fromJson(json))
          .toList();

      // 3. ربط الخيارات بالمنتجات (Grouping)
      final Map<int, List<ProductVariantModel>> variantsMap = {};
      for (var variant in variants) {
        if (!variantsMap.containsKey(variant.productId)) {
          variantsMap[variant.productId] = [];
        }
        variantsMap[variant.productId]!.add(variant);
      }

      // 4. بناء القائمة النهائية (باستخدام copyWith)
      final List<ProductModel> finalProducts = products.map((product) {
        return product.copyWith(
          variants: variantsMap[product.id] ?? [],
        );
      }).toList();

      // إزالة المنتجات التي لا تحتوي على خيارات (اختياري)
      finalProducts.removeWhere((p) => p.variants.isEmpty);

      return finalProducts;

    } catch (e) {
      throw Exception('فشل جلب المنتجات: $e');
    }
  }
}