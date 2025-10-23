import 'package:flutter/material.dart';
import 'package:pro_sport_store/features/store/data/models/category_model.dart';
import 'package:pro_sport_store/features/store/presentation/pages/product_list_page.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class CategoryCard extends StatelessWidget {
  final CategoryModel category;

  const CategoryCard({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // للوصول للألوان

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductListPage(category: category),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 150, // ارتفاع ثابت للبطاقة
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          // يمكنك استخدام لون ثابت أو صورة كخلفية
          // color: Colors.grey[200], // مثال للون
          image: DecorationImage(
            image: NetworkImage(category.imageUrl),
            fit: BoxFit.cover,
            // إضافة فلتر داكن لجعل النص أوضح
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.4),
              BlendMode.darken,
            ),
            // معالجة خطأ تحميل الصورة
            onError: (exception, stackTrace) {
              // لا تفعل شيئًا، فقط اعرض اللون
            },
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Row( // استخدام Row لوضع الاسم والسهم
            mainAxisAlignment: MainAxisAlignment.spaceBetween, // لوضع العناصر في الأطراف
            crossAxisAlignment: CrossAxisAlignment.end, // لوضع العناصر في الأسفل
            children: [
              // اسم القسم
              Text(
                category.name,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white, // نص أبيض
                  fontWeight: FontWeight.bold,
                  shadows: [ // ظل خفيف للنص
                    Shadow(
                      blurRadius: 5.0,
                      color: Colors.black.withOpacity(0.6),
                      offset: const Offset(1.0, 1.0),
                    ),
                  ],
                ),
              ),
              // أيقونة السهم
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white.withOpacity(0.8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}