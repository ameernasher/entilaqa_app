import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

class RemoteConfigService {
  final _remoteConfig = FirebaseRemoteConfig.instance;

  // مفاتيح الإعدادات التي نستخدمها
  static const String _is_ads_enabled = 'is_ads_enabled';
  static const String _banner_text = 'home_banner_text';

  // القيم الافتراضية (تُستخدم إذا فشل الجلب)
  final defaults = const <String, dynamic>{
    _is_ads_enabled: true,
    _banner_text: 'عروض حصرية تصل حتى 40% على جميع المنتجات الرياضية!',
  };

  // --- Getters للحصول على القيم (تصحيح لضمان النوع الصحيح) ---
  // نستخدم getValue().asBool() و getValue().asString() لضمان القيمة
  bool get isAdsEnabled => _remoteConfig.getBool(_is_ads_enabled);
  String get bannerText => _remoteConfig.getString(_banner_text);

  Future<void> initialize() async {
    try {
      // 1. تعيين القيم الافتراضية
      await _remoteConfig.setDefaults(defaults);

      // 2. إعدادات الجلب
      await _remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: kDebugMode
            ? const Duration(seconds: 10) // للتجربة في وضع التطوير
            : const Duration(hours: 12),
      ));

      // 3. جلب وتفعيل القيم
      await _remoteConfig.fetchAndActivate();

      if (kDebugMode) {
        // --- هذا هو المؤشر في الـ Console ---
        print('✅ Remote Config initialized successfully.');
        print('Banner Text is: ${bannerText}');
        // إضافة طباعة قيمة bool للتأكد
        print('Is Ads Enabled: $isAdsEnabled');
      }

    } catch (e) {
      if (kDebugMode) {
        print('❌ Firebase Remote Config Failed to Initialize: $e');
        // في حال حدوث خطأ، نطبع القيم الافتراضية لنعرف ما يتم استخدامه
        print('Using Default Banner Text: ${defaults[_banner_text]}');
      }
    }
  }
}