import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
// يجب استيراد Supabase لأننا نستخدم Supabase.instance.client.auth.onAuthStateChange
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pro_sport_store/features/store/data/repository/auth_repository.dart';
import 'package:pro_sport_store/features/auth/logic/bloc/auth_event.dart';
// --- الاستيراد من ملفنا (الذي يحتوي على AuthBlocState) ---
import 'package:pro_sport_store/features/auth/logic/bloc/auth_state.dart';

// (استبدل 'pro_sport_store' باسم مشروعك)

// --- تغيير النوع هنا إلى AuthBlocState ---
class AuthBloc extends Bloc<AuthEvent, AuthBlocState> {
  final AuthRepository _authRepository;
  StreamSubscription<AuthState>? _userSubscription; // AuthState هنا من Supabase

  // --- تحديث النوع في super() ---
  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthBlocState.unknown()) { // استخدام AuthBlocState.unknown()

    _userSubscription = _authRepository.authStateChanges.listen((data) {
      final user = data.session?.user;
      add(AuthUserChanged(user?.id));
    });

    on<AuthUserChanged>(_onUserChanged);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  // --- تحديث النوع في المعالج إلى AuthBlocState ---
  void _onUserChanged(AuthUserChanged event, Emitter<AuthBlocState> emit) {
    if (event.userId != null) {
      emit(AuthBlocState.authenticated(event.userId!)); // استخدام AuthBlocState.authenticated
    } else {
      emit(const AuthBlocState.unauthenticated()); // استخدام AuthBlocState.unauthenticated
    }
  }

  Future<void> _onSignOutRequested(
      AuthSignOutRequested event,
      Emitter<AuthBlocState> emit,
      ) async {
    await _authRepository.signOut();
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}