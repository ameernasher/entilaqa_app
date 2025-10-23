import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_bloc.dart';
import 'package:pro_sport_store/features/cart/logic/bloc/cart_event.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.green[600],
                size: 120,
              ),
              const SizedBox(height: 32),
              Text(
                'شكراً لطلبك من انطلاقة!',
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'تم تأكيد طلبك بنجاح. سيصل إليك خلال 24 ساعة فقط.',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(color: Colors.grey[700]),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () {
                  // 1. تصفير السلة
                  context.read<CartBloc>().add(ClearCart());

                  // 2. العودة للشاشة الرئيسية (وحذف كل الشاشات السابقة)
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 18, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
                ),
                child: const Text('العودة إلى الرئيسية'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}