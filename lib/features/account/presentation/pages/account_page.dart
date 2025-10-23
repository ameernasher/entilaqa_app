import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pro_sport_store/features/auth/logic/bloc/auth_bloc.dart';
import 'package:pro_sport_store/features/auth/logic/bloc/auth_event.dart';
import 'package:pro_sport_store/features/account/presentation/pages/edit_profile_page.dart';
// (أبقيت على الاستيرادات الأخرى لتجنب الأخطاء إذا كانت مستخدمة في مكان آخر)
// import 'package:pro_sport_store/features/account/presentation/pages/order_history_page.dart';
// import 'package:pro_sport_store/features/account/presentation/pages/saved_addresses_page.dart';
// import 'package:pro_sport_store/features/account/presentation/pages/settings_page.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUser = Supabase.instance.client.auth.currentUser;

    // Supabase يحفظ الاسم في user_metadata كـ 'full_name' والصورة كـ 'avatar_url'
    final String? userName = currentUser?.userMetadata?['full_name'] as String?;
    final String? userEmail = currentUser?.email;
    final String? photoUrl = currentUser?.userMetadata?['avatar_url'] as String?;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.grey[100];
    // اللون المستخدم في الصورة هو داكن جداً، سنستخدم خلفية الثيم
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final secondaryTextColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'حسابي',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.transparent, // لجعلها شفافة
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        children: [
          // --- 1. قسم الصورة والاسم والبريد (تصميم عصري) ---
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: theme.primaryColor.withOpacity(0.1),
                      backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                          ? NetworkImage(photoUrl)
                          : null,
                      child: (photoUrl == null || photoUrl.isEmpty)
                          ? Icon(Icons.person_outline, size: 70, color: theme.primaryColor)
                          : null,
                    ),
                    // زر التعديل الصغير على الصورة
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          // الانتقال لصفحة التعديل فوراً
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage()));
                        },
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: theme.primaryColor,
                          child: const Icon(Icons.edit, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  userName ?? 'مستخدم انطلاقة',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userEmail ?? 'لا يوجد بريد إلكتروني',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // --- 2. بطاقة تفاصيل الحساب (تحاكي تصميم الصورة) ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'تفاصيل الحساب',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            elevation: isDark ? 0 : 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  // --- الاسم (يتم عرضه للقراءة) ---
                  _buildProfileDetailRow(
                    context: context,
                    label: 'الاسم',
                    value: userName ?? 'غير محدد',
                    icon: Icons.person_outline,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage()));
                    },
                  ),
                  const Divider(height: 1, thickness: 0.5),
                  // --- البريد الإلكتروني (يتم عرضه للقراءة) ---
                  _buildProfileDetailRow(
                    context: context,
                    label: 'البريد الإلكتروني',
                    value: userEmail ?? 'غير محدد',
                    icon: Icons.email_outlined,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage()));
                    },
                  ),
                  const Divider(height: 1, thickness: 0.5),
                  // --- كلمة المرور (للتغيير) ---
                  _buildProfileDetailRow(
                    context: context,
                    label: 'كلمة المرور',
                    value: '', // لا تعرض القيمة
                    icon: Icons.lock_outline,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage()));
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 48),

          // --- 3. زر تسجيل الخروج الكبير (باللون الأحمر كما في الصورة) ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 5,
              ),
              onPressed: () {
                context.read<AuthBloc>().add(AuthSignOutRequested());
              },
              child: Text(
                'تسجيل الخروج',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- دالة مساعدة لعرض تفاصيل الحساب ---
  Widget _buildProfileDetailRow({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: Icon(icon, color: theme.primaryColor), // أيقونة صغيرة على اليسار
      title: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: isDark ? Colors.grey[400] : Colors.grey[700],
        ),
        textAlign: TextAlign.right,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textDirection: TextDirection.ltr, // لضمان عرض البريد الإلكتروني بشكل صحيح
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.edit_outlined,
            size: 18,
            color: theme.primaryColor,
          ),
        ],
      ),
      onTap: onTap, // عند الضغط، ينتقل لصفحة التعديل
      contentPadding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
    );
  }
}