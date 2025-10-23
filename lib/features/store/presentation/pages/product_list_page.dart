import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/store/data/models/category_model.dart';
import 'package:pro_sport_store/features/store/data/repository/store_repository.dart';
import 'package:pro_sport_store/features/store/logic/product_bloc/product_bloc.dart';
import 'package:pro_sport_store/features/store/logic/product_bloc/product_event.dart';
import 'package:pro_sport_store/features/store/logic/product_bloc/product_state.dart';
import 'package:pro_sport_store/features/store/presentation/widgets/product_card.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class ProductListPage extends StatelessWidget {
  final CategoryModel category;

  const ProductListPage({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    // 1. نوفر الـ Bloc لهذه الشاشة
    return BlocProvider(
      create: (context) => ProductBloc(
        // نقرأ الـ Repository الذي وفرناه في app.dart
        storeRepository: RepositoryProvider.of<StoreRepository>(context),
      )..add(FetchProducts(categoryId: category.id)), // 2. نرسل حدث "جلب المنتجات" فوراً

      child: Scaffold(
        appBar: AppBar(
          title: Text(category.name), // اسم القسم
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'المنتجات (${category.name})', // عنوان فرعي
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // 3. نستخدم BlocBuilder للاستماع للحالات
              Expanded(
                child: BlocBuilder<ProductBloc, ProductState>(
                  builder: (context, state) {

                    // --- الحالة 1: جاري التحميل ---
                    if (state.status == ProductStatus.loading || state.status == ProductStatus.initial) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // --- الحالة 2: نجح التحميل ---
                    if (state.status == ProductStatus.loaded) {

                      // (اختياري) التعامل مع حالة "لا توجد منتجات"
                      if (state.products.isEmpty) {
                        return const Center(child: Text('لا توجد منتجات في هذا القسم حالياً.'));
                      }

                      // نستخدم GridView لعرض بطاقات المنتجات
                      return GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // عمودين
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.65, // المنتجات أطول من الأقسام
                        ),
                        itemCount: state.products.length,
                        itemBuilder: (context, index) {
                          final product = state.products[index];
                          // استخدام الويدجت الجاهزة
                          return ProductCard(product: product, category: category);
                        },
                      );
                    }

                    // --- الحالة 3: حدث خطأ ---
                    if (state.status == ProductStatus.error) {
                      return Center(
                        child: Text(
                          'حدث خطأ: ${state.errorMessage}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }

                    // (حالة افتراضية)
                    return Container();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}