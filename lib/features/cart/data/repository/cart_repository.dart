import 'package:hive_flutter/hive_flutter.dart';
import 'package:pro_sport_store/features/cart/data/models/cart_item_model.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class CartRepository {
  // ... (الكونستركتور والتعريف كما هو)
  final Box<CartItemModel> _cartBox;

  CartRepository({Box<CartItemModel>? cartBox})
      : _cartBox = cartBox ?? Hive.box<CartItemModel>('cartBox');

  // 1. دالة إضافة منتج للسلة (المعدّلة)
  Future<void> addItemToCart(CartItemModel item) async {
    // المفتاح الآن هو Variant ID فقط (لأنه فريد بالفعل)
    // نستخدم id مباشرةً كمفتاح، وهو يمثل Variant ID
    final itemKey = item.id.toString();
    final existingItem = _cartBox.get(itemKey);

    if (existingItem != null) {
      // إذا كان العنصر موجوداً، نزيد الكمية
      existingItem.quantity += item.quantity;
      await _cartBox.put(itemKey, existingItem);
    } else {
      // إذا كان جديداً، نضعه في الصندوق
      await _cartBox.put(itemKey, item);
    }
  }

  // 2. دالة جلب كل المنتجات في السلة (كما هي)
  List<CartItemModel> getCartItems() {
    return _cartBox.values.toList();
  }

  // 3. دالة حذف منتج من السلة (كما هي، تستخدم المفتاح)
  Future<void> removeItemFromCart(String itemKey) async {
    await _cartBox.delete(itemKey);
  }

  // ... (بقية الدوال: increaseItemQuantity، decreaseItemQuantity، clearCart)
  // هذه الدوال تستخدم المفتاح (itemKey) الذي أصبح Variant ID، لذا لا تحتاج لتعديل.
  // ...

  // 4. دالة (Stream) لمراقبة التغييرات في السلة (كما هي)
  Stream<BoxEvent> get cartStream => _cartBox.watch();

  // 5. دالة لتصفير السلة بالكامل (كما هي)
  Future<void> clearCart() async {
    await _cartBox.clear();
  }

  // 6. دالة لزيادة كمية منتج (كما هي)
  Future<void> increaseItemQuantity(String itemKey) async {
    final existingItem = _cartBox.get(itemKey);
    if (existingItem != null) {
      existingItem.quantity++;
      await _cartBox.put(itemKey, existingItem);
    }
  }

  // 7. دالة لإنقاص كمية منتج (كما هي)
  Future<void> decreaseItemQuantity(String itemKey) async {
    final existingItem = _cartBox.get(itemKey);
    if (existingItem != null) {
      if (existingItem.quantity > 1) {
        existingItem.quantity--;
        await _cartBox.put(itemKey, existingItem);
      } else {
        await _cartBox.delete(itemKey);
      }
    }
  }
}