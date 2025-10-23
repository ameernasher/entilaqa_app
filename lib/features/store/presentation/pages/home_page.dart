import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// --- استيراد الخدمة ---
import 'package:pro_sport_store/core/services/remote_config_service.dart';
import 'package:pro_sport_store/features/store/data/repository/store_repository.dart';
import 'package:pro_sport_store/features/store/logic/category_bloc/category_bloc.dart';
import 'package:pro_sport_store/features/store/logic/category_bloc/category_event.dart';
import 'package:pro_sport_store/features/store/logic/category_bloc/category_state.dart';
import 'package:pro_sport_store/features/store/presentation/widgets/category_card.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // جلب الثيم لاستخدامه في العنوان
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // --- جلب خدمة Remote Config ---
    final remoteConfig = context.read<RemoteConfigService>();

    // --- استخدام قيمة Remote Config للتحكم في ظهور الإعلان ---
    final bool showBanner = remoteConfig.isAdsEnabled;
    final String bannerText = remoteConfig.bannerText;

    return BlocProvider(
      create: (context) => CategoryBloc(
        storeRepository: RepositoryProvider.of<StoreRepository>(context),
      )..add(FetchCategories()),

      // --- التصميم الجديد بدون AppBar ---
      child: Scaffold(
        body: SafeArea( // لاستخدام المساحة الآمنة أعلى وأسفل الشاشة
          child: ListView( // استخدام ListView بدلاً من Column + SingleChildScrollView
            padding: const EdgeInsets.all(16.0),
            children: [
              // --- عنوان "انطلاقة" في الأعلى ---
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  'انطلاقة',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // --- بانر العروض (يعتمد على Remote Config) ---
              if (showBanner)
                Container(
                  width: double.infinity,
                  height: 150,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: theme.primaryColor.withOpacity(0.8), // لون يعتمد على الثيم
                  ),
                  child: Stack(
                    children: [
                      // صورة خلفية خفيفة (تم استخدام صورة وهمية)
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/398.png',
                          fit: BoxFit.cover,
                          opacity: const AlwaysStoppedAnimation(0.2),
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.transparent,
                          ),
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            // --- النص القادم من Remote Config ---
                            bannerText,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  const Shadow(blurRadius: 5.0, color: Colors.black45)
                                ]
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              // --- نهاية البانر ---
              const SizedBox(height: 24),

              // --- عنوان "الأقسام" ---
              Text(
                'الأقسام الرئيسية',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // --- BlocBuilder لعرض الأقسام كقائمة ---
              BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  if (state.status == CategoryStatus.loading || state.status == CategoryStatus.initial) {
                    // استخدام تحميل أنسب للقائمة
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (state.status == CategoryStatus.loaded) {
                    // *استخدام ListView.separated لعرض القائمة*
                    return ListView.separated(
                      physics: const NeverScrollableScrollPhysics(), // لمنع التمرير المتداخل
                      shrinkWrap: true,
                      itemCount: state.categories.length,
                      itemBuilder: (context, index) {
                        final category = state.categories[index];
                        // استخدام بطاقة القسم الجديدة
                        return CategoryCard(category: category);
                      },
                      // الفاصل بين البطاقات
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                    );
                  }

                  if (state.status == CategoryStatus.error) {
                    return Center(
                      child: Text(
                        'حدث خطأ: ${state.errorMessage}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  return Container();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}