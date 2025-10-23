import 'package:equatable/equatable.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();
  @override
  List<Object> get props => [];
}

// هذا هو الأمر الوحيد الذي نحتاجه
// سنرسله عندما تفتح الشاشة الرئيسية
class FetchCategories extends CategoryEvent {}