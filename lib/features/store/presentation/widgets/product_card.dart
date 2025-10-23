import 'package:flutter/material.dart';
import 'package:pro_sport_store/features/store/data/models/product_model.dart';
import 'package:pro_sport_store/features/store/presentation/pages/product_detail_page.dart';
import 'package:pro_sport_store/features/store/data/models/category_model.dart';
// (استبدل 'pro_sport_store' باسم مشروعك إذا كان مختلفاً)

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final CategoryModel category;

  const ProductCard({
    super.key,
    required this.product,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // التأكد من أن المنتج لديه خيارات للعرض (Variant)
    if (product.variants.isEmpty) {
      return const SizedBox.shrink();
    }

    return InkWell(
      onTap: () {
        // 2. الانتقال لصفحة التفاصيل عند الضغط
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailPage(product: product, category: category),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 3. الصورة (نستخدم defaultImageUrl من ProductModel)
            Expanded(
              child: Image.network(
                product.defaultImageUrl, // <-- استخدام الصورة الافتراضية
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.broken_image_outlined, color: Colors.grey, size: 40),
                  );
                },
              ),
            ),

            // 4. التفاصيل (الاسم والسعر)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.defaultPrice.toStringAsFixed(2)} ر.ي', // <-- استخدام السعر الافتراضي
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}