import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/store/data/repository/store_repository.dart';
import 'package:pro_sport_store/features/store/logic/category_bloc/category_event.dart';
import 'package:pro_sport_store/features/store/logic/category_bloc/category_state.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final StoreRepository _storeRepository;

  CategoryBloc({required StoreRepository storeRepository})
      : _storeRepository = storeRepository,
        super(CategoryState.initial()) { // الحالة الابتدائية

    // تعريف ماذا نفعل عند استقبال حدث FetchCategories
    on<FetchCategories>(_onFetchCategories);
  }

  Future<void> _onFetchCategories(
      FetchCategories event,
      Emitter<CategoryState> emit,
      ) async {
    try {
      // 1. إصدار حالة "جاري التحميل"
      emit(state.copyWith(status: CategoryStatus.loading));

      // 2. جلب البيانات من الـ Repository
      final categories = await _storeRepository.fetchCategories();

      // 3. إصدار حالة "نجح التحميل" مع البيانات
      emit(state.copyWith(
        status: CategoryStatus.loaded,
        categories: categories,
      ));
    } catch (e) {
      // 4. (إذا فشل) إصدار حالة "خطأ" مع رسالة الخطأ
      emit(state.copyWith(
        status: CategoryStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}