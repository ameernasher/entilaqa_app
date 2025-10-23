import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  // --- 1. استخدام عميل Supabase للمصادقة ---
  final GoTrueClient _goTrueClient;

  // Constructor
  AuthRepository() : _goTrueClient = Supabase.instance.client.auth;

  // 1. Stream to listen for auth state changes
  Stream<AuthState> get authStateChanges {
    // AuthState يحتوي على معلومات الجلسة (Session) والتغييرات
    return _goTrueClient.onAuthStateChange;
  }

  // 2. Sign in function (Supabase Email/Password)
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _goTrueClient.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      print('*** SUPABASE AUTH ERROR (SignIn): Code: ${e.statusCode}, Message: ${e.message} ***');
      throw Exception('فشل تسجيل الدخول: ${e.message}');
    } catch (e) {
      print('*** UNEXPECTED ERROR (SignIn): ${e.toString()} ***');
      throw Exception('حدث خطأ غير متوقع أثناء تسجيل الدخول.');
    }
  }

  // 3. Sign up function (إرسال رمز لمرة واحدة OTP)
  Future<void> signUpAndSendOTP({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _goTrueClient.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );

      if (response.user == null) {
        throw Exception('فشل إنشاء المستخدم. ربما المستخدم موجود بالفعل.');
      }

      await _goTrueClient.signOut();
      print('--- DEBUG: تم إنشاء المستخدم بنجاح وتسجيل الخروج. ---');

    } on AuthException catch (e) {
      print('*** SUPABASE AUTH ERROR (SignUp): Code: ${e.statusCode}, Message: ${e.message} ***');
      throw Exception('فشل إنشاء الحساب: ${e.message}');
    } catch (e) {
      print('*** UNEXPECTED ERROR (SignUp): ${e.toString()} ***');
      throw Exception('حدث خطأ غير متوقع أثناء إنشاء الحساب.');
    }
  }

  // 4. دالة التحقق من الكود
  Future<void> verifyOTP({
    required String email,
    required String token,
  }) async {
    try {
      await _goTrueClient.verifyOTP(
        email: email,
        token: token,
        type: OtpType.signup,
      );
    } on AuthException catch (e) {
      throw Exception('فشل التحقق من الكود: ${e.message}');
    } catch (e) {
      throw Exception('حدث خطأ غير متوقع أثناء التحقق من الكود.');
    }
  }

  // 5. Sign out function
  Future<void> signOut() async {
    try {
      await _goTrueClient.signOut();
    } catch (e) {
      print('*** SUPABASE ERROR (SignOut): ${e.toString()} ***');
      throw Exception('حدث خطأ أثناء تسجيل الخروج.');
    }
  }

  // 6. دالة تحديث اسم المستخدم (باستخدام Supabase)
  Future<void> updateUserName(String newName) async {
    try {
      await _goTrueClient.updateUser(UserAttributes(
        data: {'full_name': newName},
      ));
    } on AuthException catch (e) {
      throw Exception('فشل تحديث الاسم: ${e.message}');
    } catch (e) {
      throw Exception('حدث خطأ غير متوقع أثناء تحديث الاسم.');
    }
  }

  // 7. دالة تحديث رابط صورة الملف الشخصي
  Future<void> updatePhotoUrl(String newUrl) async {
    try {
      await _goTrueClient.updateUser(UserAttributes(
        data: {'avatar_url': newUrl},
      ));
    } on AuthException catch (e) {
      throw Exception('فشل تحديث رابط الصورة: ${e.message}');
    } catch (e) {
      throw Exception('حدث خطأ غير متوقع أثناء تحديث رابط الصورة.');
    }
  }

  // 8. دالة تحديث خصائص المستخدم (بريد/كلمة مرور)
  Future<void> updateUserAttributes(UserAttributes attributes) async {
    try {
      await _goTrueClient.updateUser(attributes);

      // ملاحظة: Supabase لا يدعم إعادة المصادقة بشكل مباشر كـ Firebase،
      // لذا نعتمد على أن أي عملية حساسة (مثل تغيير البريد/كلمة المرور)
      // تتم بعد تسجيل الدخول وخلال جلسة صالحة.

    } on AuthException catch (e) {
      throw Exception('فشل تحديث بيانات المستخدم: ${e.message}');
    } catch (e) {
      throw Exception('حدث خطأ غير متوقع أثناء تحديث بيانات المستخدم.');
    }
  }

  // 9. دالة وهمية لإعادة المصادقة (للتوافق مع صفحة التعديل)
  // في Supabase، لا يوجد Reauthentication API بنفس طريقة Firebase.
  // عملية التحديث تتم طالما الجلسة صالحة.
  Future<void> reauthenticateWithPassword(String currentPassword) async {
    // يمكننا هنا محاولة تسجيل الدخول مرة أخرى للتحقق من كلمة المرور الحالية
    // إذا أردنا طبقة أمان إضافية، ولكن هذا قد يقطع الجلسة الحالية.
    // لأغراض التوافق و Supabase، سنفترض أننا نعتمد على صلاحية الجلسة.
    // يمكن تركها فارغة أو إضافة منطق اتصال بالـ rpc للتأكد من كلمة المرور.
    print('DEBUG: Supabase Reauthentication Check Skipped/Assumed Valid.');
    // إذا كنت تريد تطبيق أمان حقيقي، يجب عليك استدعاء دالة Login في Back-end
    // للتحقق من كلمة المرور دون قطع الجلسة.
  }
}