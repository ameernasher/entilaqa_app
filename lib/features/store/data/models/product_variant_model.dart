import 'package:equatable/equatable.dart';

class ProductVariantModel extends Equatable {
  final int id;
  final int productId;
  final String variantName; // المقاس أو اللون أو الخيار
  final int stockQuantity;
  final double price;
  final String imageUrl;

  const ProductVariantModel({
    required this.id,
    required this.productId,
    required this.variantName,
    required this.stockQuantity,
    required this.price,
    required this.imageUrl,
  });

  // دالة لتحويل JSON إلى كائن Dart (النسخة الآمنة)
  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantModel(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      variantName: json['variant_name'] ?? 'خيار غير مسمى',
      stockQuantity: json['stock_quantity'] ?? 0,
      price: (json['price'] as num? ?? 0.0).toDouble(),
      imageUrl: json['image_url'] ?? '',
    );
  }

  @override
  List<Object?> get props => [id, productId, variantName, stockQuantity, price, imageUrl];
}