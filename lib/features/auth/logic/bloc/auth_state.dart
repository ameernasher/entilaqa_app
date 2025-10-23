import 'package:equatable/equatable.dart';

// الحالات هي "النتائج" التي يصدرها الـ Bloc
enum AuthStatus { authenticated, unauthenticated, unknown }

// --- تم تغيير الاسم هنا من AuthState إلى AuthBlocState ---
class AuthBlocState extends Equatable {
  final AuthStatus status;
  final String? userId;

  const AuthBlocState._({
    required this.status,
    this.userId,
  });

  // الحالة الابتدائية (غير معروف)
  const AuthBlocState.unknown() : this._(status: AuthStatus.unknown);

  // حالة "مسجل دخوله"
  const AuthBlocState.authenticated(String userId)
      : this._(status: AuthStatus.authenticated, userId: userId);

  // حالة "غير مسجل"
  const AuthBlocState.unauthenticated()
      : this._(status: AuthStatus.unauthenticated);

  @override
  List<Object?> get props => [status, userId];
}