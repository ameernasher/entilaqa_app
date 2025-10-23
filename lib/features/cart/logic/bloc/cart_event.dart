import 'package:equatable/equatable.dart';
import 'package:pro_sport_store/features/cart/data/models/cart_item_model.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object> get props => [];
}

// حدث لبدء تحميل السلة (لأول مرة)
class LoadCart extends CartEvent {}

// حدث لإضافة منتج
class AddItemToCart extends CartEvent {
  final CartItemModel item;
  const AddItemToCart(this.item);
  @override
  List<Object> get props => [item];
}

// حدث لحذف منتج (نستخدم المفتاح المركب)
class RemoveItemFromCart extends CartEvent {
  final String itemKey;
  const RemoveItemFromCart(this.itemKey);
  @override
  List<Object> get props => [itemKey];
}
// حدث لتصفير السلة (بعد نجاح الطلب)
class ClearCart extends CartEvent {}

// حدث لزيادة الكمية
class IncreaseItemQuantity extends CartEvent {
  final String itemKey;
  const IncreaseItemQuantity(this.itemKey);
  @override List<Object> get props => [itemKey];
}

// حدث لإنقاص الكمية
class DecreaseItemQuantity extends CartEvent {
  final String itemKey;
  const DecreaseItemQuantity(this.itemKey);
  @override List<Object> get props => [itemKey];
}