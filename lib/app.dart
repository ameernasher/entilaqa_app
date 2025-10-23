import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pro_sport_store/core/theme/app_theme.dart';
import 'package:pro_sport_store/core/widgets/splash_page.dart';
import 'package:pro_sport_store/features/account/presentation/pages/account_page.dart';
import 'package:pro_sport_store/features/store/data/repository/auth_repository.dart';
import 'package:pro_sport_store/features/auth/logic/bloc/auth_bloc.dart';
import 'package:pro_sport_store/features/auth/logic/bloc/auth_state.dart';
import 'package:pro_sport_store/features/store/presentation/pages/login_page.dart';
import 'package:pro_sport_store/features/cart/data/repository/cart_repository.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_bloc.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_event.dart';
import 'package:pro_sport_store/features/cart/presentation/pages/cart_page.dart';
import 'package:pro_sport_store/features/store/data/repository/store_repository.dart';
import 'package:pro_sport_store/features/store/presentation/pages/home_page.dart';
import 'features/onboarding/presentation/pages/welcome_page.dart';
// --- استيراد الخدمة الجديدة ---
import 'package:pro_sport_store/core/services/remote_config_service.dart';

class App extends StatelessWidget {
  // 1. تعريف الخدمة كـ final هنا
  final RemoteConfigService remoteConfigService;

  const App({super.key, required this.remoteConfigService});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => StoreRepository()),
        RepositoryProvider(create: (context) => CartRepository()),
        // 2. تمرير الخدمة كـ Provider باستخدام .value
        RepositoryProvider.value(value: remoteConfigService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => CartBloc(
              cartRepository: context.read<CartRepository>(),
            )..add(LoadCart()),
          ),
        ],
        child: const AppController(),
      ),
    );
  }
}

// ... بقية كود AppController و MainAppScreen بدون تغيير ...
class AppController extends StatelessWidget {
  const AppController({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'انطلاقة',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,

      home: const WelcomePage(),
    );
  }
}

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    HomePage(),
    CartPage(),
    AccountPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),

      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'السلة',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey[600],
        onTap: _onItemTapped,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}