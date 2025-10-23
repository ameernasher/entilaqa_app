import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pro_sport_store/features/store/data/repository/auth_repository.dart';
// (استبدل 'pro_sport_store' باسم مشروعك إذا كان مختلفاً)

enum LoginMode { signIn, signUp, verifyOtp } // --- 1. إضافة حالة التحقق ---

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _otpController = TextEditingController(); // --- 2. متحكم الكود ---

  bool _isLoading = false;
  LoginMode _mode = LoginMode.signIn; // --- 3. استخدام enum الجديدة ---
  String? _emailToVerify; // لحفظ البريد بعد التسجيل لإرساله للتحقق

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _otpController.dispose(); // --- 4. التخلص من متحكم الكود ---
    super.dispose();
  }

  // --- دالة معالجة ضغطة الزر الرئيسية ---
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final authRepo = RepositoryProvider.of<AuthRepository>(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() { _isLoading = true; });

    try {
      if (_mode == LoginMode.signIn) {
        // --- وضع تسجيل الدخول ---
        await authRepo.signInWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

      } else if (_mode == LoginMode.signUp) {
        // --- وضع إنشاء حساب (يرسل كود) ---
        await authRepo.signUpAndSendOTP(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          name: _nameController.text.trim(),
        );

        if (!mounted) return;

        // الانتقال لوضع التحقق بعد نجاح التسجيل
        setState(() {
          _emailToVerify = _emailController.text.trim();
          _mode = LoginMode.verifyOtp;
          _isLoading = false;
        });

        messenger.showSnackBar(
          const SnackBar(
            content: Text('تم إنشاء الحساب بنجاح! يرجى إدخال الكود المرسل لبريدك الإلكتروني للتفعيل.', style: TextStyle(fontFamily: 'Cairo')),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );

      } else if (_mode == LoginMode.verifyOtp) {
        // --- وضع التحقق من الكود (OTP) ---
        await authRepo.verifyOTP(
          email: _emailToVerify!, // يجب أن يكون محفوظاً
          token: _otpController.text.trim(),
        );

        if (!mounted) return;

        // إذا نجح التحقق، AuthBloc سيقوم بتسجيل الدخول تلقائياً
        messenger.showSnackBar(
          const SnackBar(
            content: Text('تم تفعيل حسابك بنجاح! جاري تسجيل الدخول...', style: TextStyle(fontFamily: 'Cairo')),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 3),
          ),
        );
      }

    } catch (e) {
      print('*** UI ERROR (_submitForm Catch): ${e.toString()} ***');
      if (!mounted) return;

      setState(() { _isLoading = false; });

      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', ''), style: const TextStyle(fontFamily: 'Cairo')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // في وضع التحقق، لا نغير حالة التحميل إذا نجح، لكي يسمح للـ Bloc بالانتقال
      if (_mode != LoginMode.verifyOtp && mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  // --- دالة مساعدة لزر التبديل ---
  void _toggleMode() {
    setState(() {
      _mode = (_mode == LoginMode.signIn) ? LoginMode.signUp : LoginMode.signIn;
      _formKey.currentState?.reset();
      _emailToVerify = null; // مسح البريد في حالة الرجوع
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.grey[50];
    // final textColor = isDark ? Colors.white : Colors.black87; // لم نستخدمها بشكل مباشر

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isDark ? null : [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ]
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // --- الشعار والعنوان ---
                      Icon(Icons.sports_soccer_outlined, size: 60, color: theme.primaryColor),
                      const SizedBox(height: 16),
                      Text(
                        'انطلاقة',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _mode == LoginMode.signIn ? 'سجل الدخول للمتابعة' :
                        _mode == LoginMode.signUp ? 'أنشئ حسابك الجديد' :
                        'أدخل كود التحقق', // --- عنوان جديد لحالة التحقق ---
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 32),

                      // --- حقل الاسم (يظهر في وضع التسجيل فقط) ---
                      if (_mode == LoginMode.signUp) ...[
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'الاسم الكامل', prefixIcon: Icon(Icons.person_outline)),
                          validator: (value) => (value == null || value.isEmpty) ? 'الرجاء إدخال اسمك' : null,
                        ),
                        const SizedBox(height: 16),
                      ],
                      // --- حقل البريد الإلكتروني (يظهر في وضع الدخول والتسجيل فقط) ---
                      if (_mode != LoginMode.verifyOtp) ...[
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined)),
                          validator: (value) => (value == null || !value.contains('@')) ? 'بريد إلكتروني غير صالح' : null,
                        ),
                        const SizedBox(height: 16),
                      ],
                      // --- حقل كلمة المرور (يظهر في وضع الدخول والتسجيل فقط) ---
                      if (_mode != LoginMode.verifyOtp) ...[
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: 'كلمة المرور', prefixIcon: Icon(Icons.lock_outline)),
                          validator: (value) => (value == null || value.length < 6) ? 'كلمة المرور قصيرة جداً (6+ أحرف)' : null,
                        ),
                        const SizedBox(height: 24),
                      ],

                      // --- حقل كود التحقق (يظهر في وضع التحقق فقط) ---
                      if (_mode == LoginMode.verifyOtp) ...[
                        TextFormField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 6, // 6 أرقام
                          style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: 10),
                          decoration: InputDecoration(
                            labelText: 'كود التحقق (6 أرقام)',
                            counterText: '', // لإخفاء عداد الأحرف
                          ),
                          validator: (value) => (value == null || value.length != 6) ? 'الرجاء إدخال الكود المكون من 6 أرقام' : null,
                        ),
                        const SizedBox(height: 24),
                      ],

                      // --- زر الإجراء الرئيسي ---
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                        onPressed: _submitForm,
                        child: Text(
                          _mode == LoginMode.signIn ? 'تسجيل الدخول' :
                          _mode == LoginMode.signUp ? 'إنشاء حساب' :
                          'تأكيد الكود', // --- نص الزر الجديد ---
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- زر التبديل (يظهر في وضع الدخول والتسجيل فقط) ---
                      if (_mode != LoginMode.verifyOtp)
                        TextButton(
                          onPressed: _toggleMode,
                          child: Text(
                            _mode == LoginMode.signIn
                                ? 'ليس لديك حساب؟ أنشئ واحداً'
                                : 'لديك حساب بالفعل؟ سجل الدخول',
                            style: TextStyle(color: theme.primaryColor),
                          ),
                        ),

                      // --- زر العودة (في وضع التحقق) ---
                      if (_mode == LoginMode.verifyOtp)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _mode = LoginMode.signUp;
                              _otpController.clear();
                              _emailToVerify = null;
                            });
                          },
                          child: const Text('إلغاء والعودة لإنشاء الحساب'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}