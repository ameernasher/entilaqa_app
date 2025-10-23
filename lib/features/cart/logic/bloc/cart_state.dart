import 'package:equatable/equatable.dart';
import 'package:pro_sport_store/features/cart/data/models/cart_item_model.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

enum CartStatus { initial, loading, loaded, error }

class CartState extends Equatable {
  final CartStatus status;
  final List<CartItemModel> items;
  final String? errorMessage;

  const CartState({
    required this.status,
    this.items = const [],
    this.errorMessage,
  });

  // حساب إجمالي السعر تلقائياً
  double get totalAmount {
    return items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  factory CartState.initial() {
    return const CartState(status: CartStatus.initial);
  }

  CartState copyWith({
    CartStatus? status,
    List<CartItemModel>? items,
    String? errorMessage,
  }) {
    return CartState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}