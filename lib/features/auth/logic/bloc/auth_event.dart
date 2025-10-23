import 'package:equatable/equatable.dart';

// الأحداث هي "الأوامر" التي نرسلها للـ Bloc
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

// هذا الحدث يُرسل عند تسجيل الخروج
class AuthSignOutRequested extends AuthEvent {}

// هذا الحدث خاص بالـ Bloc ليراقب التغييرات (لن نرسله يدوياً)
// --- التعديل هنا: تمت إزالة الـ '_' ---
class AuthUserChanged extends AuthEvent {
  final String? userId;
  const AuthUserChanged(this.userId);
  @override
  List<Object?> get props => [userId];
}