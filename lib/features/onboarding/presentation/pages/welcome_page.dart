import 'package:flutter/material.dart';
import 'package:pro_sport_store/features/store/presentation/widgets/auth_wrapper.dart'; // للانتقال للبوابة
// (استبدل 'pro_sport_store' باسم مشروعك)

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // final screenSize = MediaQuery.of(context).size; // لم نعد نحتاجها بدون الكرة
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. الخلفية
          Image.asset(
            'assets/images/78.jpg', // <--- تأكد من هذا المسار
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[900]),
          ),

          // 2. المحتوى (الشعار والنص) - تم تبسيطه وحذف كرة السلة
          Positioned.fill(
            child: Container(
              // تدرج خفيف فوق الخلفية لجعل النص أوضح
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.3), Colors.black.withOpacity(0.6)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- الشعار والنص ---
                  // تم حذف الـ Stack الذي كان يحتوي على كرة السلة
                  Column(
                    children: [
                      // --- صورة الشعار (اللوجو) ---
                     /* Image.asset(
                        'assets/', // <--- تأكد من هذا المسار
                        width: 80, // كبر الحجم قليلاً
                        //  *** تم حذف خاصية color: Colors.white ***
                        //  الآن سيظهر اللوجو بلونه الأصلي في ملف الصورة
                      ),*/
                      const SizedBox(height: 200),
                      Text(
                        'انطلاقة',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              blurRadius: 10.0,
                              color: Colors.black.withOpacity(0.5),
                              offset: const Offset(2.0, 2.0),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- الشعار النصي ---
                  Text(
                    'وجهتك الأولى لأشهر الماركات الرياضية',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),

          // 3. زر "ابدأ الآن" في الأسفل
          Positioned(
            bottom: 50,
            left: 24,
            right: 24,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const AuthWrapper()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: const Text('ابدأ الآن'),
            ),
          ),
        ],
      ),
    );
  }
}