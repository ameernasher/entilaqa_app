import 'dart:io';
// تم حذف: import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p; // لاستخدام دالة extension
import 'package:pro_sport_store/features/store/data/repository/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final _supabase = Supabase.instance.client; // جلب عميل Supabase
  final _currentUser = Supabase.instance.client.auth.currentUser;

  bool _isSavingName = false;
  bool _isUploadingPhoto = false;
  bool _isSavingAttributes = false;

  File? _selectedImageFile;
  String? _currentPhotoUrl;

  late AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    _authRepository = context.read<AuthRepository>();
    _nameController.text = _currentUser?.userMetadata?['full_name'] ?? '';
    _emailController.text = _currentUser?.email ?? '';
    _currentPhotoUrl = _currentUser?.userMetadata?['avatar_url'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- 1. دالة اختيار ورفع الصورة (باستخدام Supabase Storage) ---
  Future<void> _pickAndUploadImage() async {
    if (_isUploadingPhoto) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (pickedFile != null) {
      setState(() {
        _selectedImageFile = File(pickedFile.path);
        _isUploadingPhoto = true;
      });

      try {
        final userId = _currentUser!.id;
        final fileExtension = p.extension(pickedFile.name);
        // المسار في Supabase Storage
        final storagePath = 'profile_pictures/$userId$fileExtension';

        // 1. رفع الملف (باستخدام upsert=true للاستبدال إذا كان موجوداً)
        await _supabase.storage.from('profile_pictures').upload(
          storagePath,
          _selectedImageFile!,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );

        // 2. الحصول على الرابط العام (Public URL)
        final publicUrl = _supabase.storage
            .from('profile_pictures')
            .getPublicUrl(storagePath);

        // 3. تحديث رابط الصورة في Supabase Metadata (في جدول auth.users)
        await _authRepository.updatePhotoUrl(publicUrl);

        setState(() {
          _currentPhotoUrl = publicUrl;
          _selectedImageFile = null;
        });

        if (!mounted) return;
        _showSnackbar('تم تحديث الصورة بنجاح', Colors.green);

      } on StorageException catch (e) {
        if (!mounted) return;
        _showSnackbar('فشل رفع الصورة (Storage): ${e.message}', Colors.red);
      } catch (e) {
        if (!mounted) return;
        _showSnackbar('فشل رفع الصورة: ${e.toString()}', Colors.red);
      } finally {
        if (mounted) setState(() { _isUploadingPhoto = false; });
      }
    }
  }

  // --- 2. دالة تحديث اسم المستخدم (مباشر) ---
  Future<void> _saveProfileName() async {
    final newName = _nameController.text.trim();
    final currentName = _currentUser?.userMetadata?['full_name'] ?? '';
    if (newName.isEmpty || newName == currentName || _isSavingName) return;

    setState(() { _isSavingName = true; });
    try {
      await _authRepository.updateUserName(newName);
      if (!mounted) return;
      _showSnackbar('تم تحديث الاسم بنجاح', Colors.green);
      // لا نحتاج لإعادة تحميل البيانات لأن AuthBloc سيحدثها تلقائياً (بشكل مثالي)
    } catch (e) {
      if (!mounted) return;
      _showSnackbar('فشل تحديث الاسم: ${e.toString().replaceFirst("Exception: ", "")}', Colors.red);
    } finally {
      if (mounted) setState(() { _isSavingName = false; });
    }
  }

  // --- 3. دالة تحديث الخصائص الحساسة (بريد/كلمة مرور) ---
  Future<void> _saveSensitiveAttributes() async {
    if (!_formKey.currentState!.validate() || _isSavingAttributes) return;

    final newEmail = _emailController.text.trim();
    final newPassword = _passwordController.text.trim();
    final currentEmail = _currentUser?.email ?? '';

    final bool emailChanged = newEmail != currentEmail;
    final bool passwordChanged = newPassword.isNotEmpty;

    if (!emailChanged && !passwordChanged) {
      _showSnackbar('لم تقم بإجراء أي تغييرات', Colors.orange);
      return;
    }

    setState(() { _isSavingAttributes = true; });

    try {
      final attributes = UserAttributes(
        email: emailChanged ? newEmail : null,
        password: passwordChanged ? newPassword : null,
      );

      await _authRepository.updateUserAttributes(attributes);

      if (!mounted) return;

      String message = '';
      if (emailChanged && passwordChanged) {
        message = 'تم تحديث البريد وكلمة المرور بنجاح. قد تحتاج إلى تأكيد بريدك الجديد.';
      } else if (emailChanged) {
        message = 'تم إرسال طلب تغيير البريد. يرجى التحقق من بريدك الجديد للتأكيد.';
      } else if (passwordChanged) {
        message = 'تم تحديث كلمة المرور بنجاح!';
      }

      _showSnackbar(message, Colors.green, duration: 5);
      _passwordController.clear();

    } catch (e) {
      if (!mounted) return;
      _showSnackbar('فشل التحديث: ${e.toString().replaceFirst("Exception: ", "")}', Colors.red);
    } finally {
      if (mounted) setState(() { _isSavingAttributes = false; });
    }
  }

  // --- دالة مساعدة لإظهار Snackbar ---
  void _showSnackbar(String message, Color color, {int duration = 3}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: color,
        duration: Duration(seconds: duration),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل الملف الشخصي'),
        actions: [
          // زر حفظ الاسم المنفصل
          TextButton(
            onPressed: _isSavingName ? null : _saveProfileName,
            child: _isSavingName
                ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                : Text('حفظ الاسم', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          // --- 1. قسم الصورة ---
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: theme.primaryColor.withOpacity(0.1),
                  backgroundImage: _selectedImageFile != null
                      ? FileImage(_selectedImageFile!)
                      : (_currentPhotoUrl != null && _currentPhotoUrl!.isNotEmpty)
                      ? NetworkImage(_currentPhotoUrl!)
                      : null,
                  child: (_selectedImageFile == null && (_currentPhotoUrl == null || _currentPhotoUrl!.isEmpty))
                      ? Icon(Icons.person_outline, size: 70, color: theme.primaryColor)
                      : null,
                ),
                if(_isUploadingPhoto)
                  const Positioned.fill(child: Center(child: CircularProgressIndicator())),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: theme.primaryColor,
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 20),
                      onPressed: _isUploadingPhoto ? null : _pickAndUploadImage,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // --- 2. حقل تعديل الاسم ---
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'الاسم الكامل',
              prefixIcon: Icon(Icons.person_outline),
            ),
            onFieldSubmitted: (_) => _saveProfileName(),
          ),
          const SizedBox(height: 32),

          // --- 3. بطاقة لتحديث الخصائص الحساسة (بريد/كلمة مرور) ---
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: isDark ? null : [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 8)],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'تحديث معلومات الدخول',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 24),

                  // --- حقل البريد الإلكتروني ---
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني الجديد',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || !value.contains('@')) {
                        return 'بريد إلكتروني غير صالح';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- حقل كلمة المرور ---
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'كلمة المرور الجديدة (اتركها فارغة لعدم التغيير)',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) {
                      if (value != null && value.isNotEmpty && value.length < 6) {
                        return 'كلمة المرور قصيرة جداً (6+ أحرف)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // --- زر الحفظ ---
                  ElevatedButton(
                    onPressed: _isSavingAttributes ? null : _saveSensitiveAttributes,
                    child: _isSavingAttributes
                        ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                        : const Text('حفظ التغييرات'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}