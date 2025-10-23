import 'package:equatable/equatable.dart';
import 'package:pro_sport_store/features/store/data/models/product_model.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

enum ProductStatus { initial, loading, loaded, error }

class ProductState extends Equatable {
  final ProductStatus status;
  final List<ProductModel> products;
  final String? errorMessage;

  const ProductState({
    required this.status,
    this.products = const [],
    this.errorMessage,
  });

  // 1. الحالة الابتدائية
  factory ProductState.initial() {
    return const ProductState(status: ProductStatus.initial);
  }

  // دالة مساعدة للنسخ
  ProductState copyWith({
    ProductStatus? status,
    List<ProductModel>? products,
    String? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, products, errorMessage];
}