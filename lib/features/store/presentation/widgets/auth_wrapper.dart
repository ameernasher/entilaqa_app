import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/app.dart';
import 'package:pro_sport_store/core/widgets/splash_page.dart';
import 'package:pro_sport_store/features/auth/logic/bloc/auth_bloc.dart';
// --- الاستيراد لملف AuthBlocState ---
import 'package:pro_sport_store/features/auth/logic/bloc/auth_state.dart';
import 'package:pro_sport_store/features/store/presentation/pages/login_page.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // --- يجب التأكد من استخدام AuthBlocState هنا ---
    return BlocBuilder<AuthBloc, AuthBlocState>( // <-- تم التغيير إلى AuthBlocState
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.authenticated:
            return const MainAppScreen();
          case AuthStatus.unauthenticated:
            return const LoginPage();
          case AuthStatus.unknown:
            return const SplashPage();
        }
      },
    );
  }
}