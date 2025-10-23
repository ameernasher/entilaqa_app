import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/store/data/repository/store_repository.dart';
import 'package:pro_sport_store/features/store/logic/product_bloc/product_event.dart';
import 'package:pro_sport_store/features/store/logic/product_bloc/product_state.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final StoreRepository _storeRepository;

  ProductBloc({required StoreRepository storeRepository})
      : _storeRepository = storeRepository,
        super(ProductState.initial()) {

    // تعريف ماذا نفعل عند استقبال حدث FetchProducts
    on<FetchProducts>(_onFetchProducts);
  }

  Future<void> _onFetchProducts(
      FetchProducts event,
      Emitter<ProductState> emit,
      ) async {
    try {
      emit(state.copyWith(status: ProductStatus.loading));

      // 2. جلب البيانات من الـ Repository
      // *** نستخدم الدالة الثانية التي جهزناها ***
      final products = await _storeRepository.fetchProductsByCategory(event.categoryId);

      // 3. إصدار حالة "نجح التحميل" مع البيانات
      emit(state.copyWith(
        status: ProductStatus.loaded,
        products: products,
      ));
    } catch (e) {
      // 4. (إذا فشل) إصدار حالة "خطأ"
      emit(state.copyWith(
        status: ProductStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}