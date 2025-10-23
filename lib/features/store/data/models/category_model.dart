import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  final int id;
  final String name;
  final String imageUrl;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  // دالة لتحويل بيانات Supabase (JSON) إلى كائن Dart
  // دالة لتحويل بيانات Supabase (JSON) إلى كائن Dart
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0, // إذا كان الـ ID فارغاً، اجعله 0

      name: json['name'] ?? 'قسم غير مسمى', // إذا كان الاسم فارغاً

      imageUrl: json['image_url'] ?? '', // إذا كان الرابط فارغاً
    );
  }

  @override
  List<Object?> get props => [id, name, imageUrl];
}