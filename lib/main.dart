import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pro_sport_store/app.dart';
import 'package:pro_sport_store/features/cart/data/models/cart_item_model.dart';
// --- 1. استيراد ملف الخيارات الذي تم إنشاؤه ---
import 'package:pro_sport_store/firebase_options.dart';
// --- استيراد الخدمة الجديدة ---
import 'package:pro_sport_store/core/services/remote_config_service.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

Future<void> main() async {
  // 1. ضمان تهيئة Flutter قبل كل شيء
  WidgetsFlutterBinding.ensureInitialized();

  // --- 2. تهيئة Firebase باستخدام الخيارات المحددة ---
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // استخدام ملفك الجديد
  );

  // 3. تهيئة Hive (قاعدة البيانات المحلية)
  await Hive.initFlutter();
  Hive.registerAdapter(CartItemModelAdapter());
  await Hive.openBox<CartItemModel>('cartBox');

  // 4. تهيئة Supabase (للمصادقة وقاعدة البيانات)
  await Supabase.initialize(
    url: 'https://aajcabnnlbcmzbcndawp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFhamNhYm5ubGJjbXpiY25kYXdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA5NzU4OTYsImV4cCI6MjA3NjU1MTg5Nn0.nzKbJHr9rZJhnSY3t0R7unbtLXw6fLxo11UQhytZmoM',
  );

  // --- 5. تهيئة Remote Config ---
  final remoteConfigService = RemoteConfigService();
  await remoteConfigService.initialize();

  // 6. تشغيل التطبيق (مع تمرير الخدمة)
  runApp(App(remoteConfigService: remoteConfigService));
}