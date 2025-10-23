import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object> get props => [];
}

// هذا الحدث يحمل "رقم القسم" الذي نريد جلب منتجاته
class FetchProducts extends ProductEvent {
  final int categoryId;

  const FetchProducts({required this.categoryId});

  @override
  List<Object> get props => [categoryId];
}