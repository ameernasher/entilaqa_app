import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/cart/data/repository/cart_repository.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_event.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_state.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class CartBloc extends Bloc<CartEvent, CartState> {
  // --- 1. التأكد من تعريف المتغير ---
  final CartRepository _cartRepository;

  // --- 2. التأكد من الكونستركتور ---
  CartBloc({required CartRepository cartRepository})
      : _cartRepository = cartRepository, // التأكد من الإسناد
        super(CartState.initial()) {

    // تعريف معالجات الأحداث
    on<LoadCart>(_onLoadCart);
    on<AddItemToCart>(_onAddItemToCart);
    on<RemoveItemFromCart>(_onRemoveItemFromCart);
    on<ClearCart>(_onClearCart); // معالج تصفير السلة
    on<IncreaseItemQuantity>(_onIncreaseItemQuantity); // معالج الزيادة
    on<DecreaseItemQuantity>(_onDecreaseItemQuantity); // معالج النقصان

    // الاستماع لأي تغييرات في Hive Box
    _cartRepository.cartStream.listen((_) {
      add(LoadCart()); // أعد تحميل السلة عند أي تغيير
    });
  }

  // دالة تحميل السلة
  void _onLoadCart(LoadCart event, Emitter<CartState> emit) {
    try {
      // التأكد من استخدام state بشكل صحيح
      emit(state.copyWith(status: CartStatus.loading));
      final items = _cartRepository.getCartItems(); // استخدام _cartRepository
      emit(state.copyWith(status: CartStatus.loaded, items: items));
    } catch (e) {
      emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    }
  }

  // دالة إضافة منتج
  Future<void> _onAddItemToCart(AddItemToCart event, Emitter<CartState> emit) async {
    try {
      await _cartRepository.addItemToCart(event.item); // استخدام _cartRepository
      // لا نحتاج لإصدار حالة هنا، المستمع يفعل ذلك
    } catch (e) {
      emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    }
  }

  // دالة حذف منتج
  Future<void> _onRemoveItemFromCart(RemoveItemFromCart event, Emitter<CartState> emit) async {
    try {
      await _cartRepository.removeItemFromCart(event.itemKey); // استخدام _cartRepository
      // المستمع يفعل ذلك
    } catch (e) {
      emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    }
  }

  // دالة تصفير السلة
  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    try {
      await _cartRepository.clearCart(); // استخدام _cartRepository
      // المستمع يفعل ذلك
    } catch (e) {
      emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    }
  }

  // --- 3. دالة زيادة الكمية ---
  Future<void> _onIncreaseItemQuantity(IncreaseItemQuantity event, Emitter<CartState> emit) async {
    try {
      await _cartRepository.increaseItemQuantity(event.itemKey); // استخدام _cartRepository
      // المستمع يفعل ذلك
    } catch (e) {
      emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString())); // استخدام state
    }
  }

  // --- 4. دالة إنقاص الكمية ---
  Future<void> _onDecreaseItemQuantity(DecreaseItemQuantity event, Emitter<CartState> emit) async {
    try {
      await _cartRepository.decreaseItemQuantity(event.itemKey); // استخدام _cartRepository
      // المستمع يفعل ذلك
    } catch (e) {
      emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString())); // استخدام state
    }
  }

} // <-- تأكد من وجود القوس النهائي للكلاس