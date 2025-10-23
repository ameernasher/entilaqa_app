import 'package:equatable/equatable.dart';
import 'package:pro_sport_store/features/store/data/models/category_model.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

// نستخدم enum لتعريف الحالات الرئيسية
enum CategoryStatus { initial, loading, loaded, error }

class CategoryState extends Equatable {
  final CategoryStatus status;
  final List<CategoryModel> categories;
  final String? errorMessage;

  const CategoryState({
    required this.status,
    this.categories = const [], // القيمة الافتراض Bية قائمة فارغة
    this.errorMessage,
  });

  // 1. الحالة الابتدائية
  factory CategoryState.initial() {
    return const CategoryState(status: CategoryStatus.initial);
  }

  // دالة مساعدة لنسخ الحالة وتغيير بعض القيم
  CategoryState copyWith({
    CategoryStatus? status,
    List<CategoryModel>? categories,
    String? errorMessage,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, categories, errorMessage];
}