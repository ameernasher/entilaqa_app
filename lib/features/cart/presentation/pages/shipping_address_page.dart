import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:pro_sport_store/features/cart/presentation/pages/payment_page.dart';
// (استبدل 'pro_sport_store' باسم مشروعك)
// (سنضيف واجهة الدفع لاحقاً)
// import 'payment_page.dart';

class ShippingAddressPage extends StatefulWidget {
  const ShippingAddressPage({super.key});

  @override
  State<ShippingAddressPage> createState() => _ShippingAddressPageState();
}

class _ShippingAddressPageState extends State<ShippingAddressPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();

  bool _isGettingLocation = false; // متغير للتحكم في التحميل

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // --- 1. الدالة الذكية الجديدة ---
  // --- الدالة الذكية الجديدة (مع طباعة إضافية) ---
  Future<void> _getCurrentLocation() async {
    setState(() { _isGettingLocation = true; });
    print("--- DEBUG: Starting _getCurrentLocation ---"); // طباعة البداية

    try {
      // 1. التحقق من أذونات الموقع
      print("--- DEBUG: Checking location permission... ---");
      LocationPermission permission = await Geolocator.checkPermission();
      print("--- DEBUG: Permission status: $permission ---");

      if (permission == LocationPermission.denied) {
        print("--- DEBUG: Requesting location permission... ---");
        permission = await Geolocator.requestPermission();
        print("--- DEBUG: Permission status after request: $permission ---");
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          print("*** ERROR: Location permission denied. ***");
          throw Exception('تم رفض إذن تحديد الموقع');
        }
      }

      // 2. جلب الموقع
      print("--- DEBUG: Getting current position... ---");
      // زيادة مهلة الانتظار قليلاً (اختياري)
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium, // تقليل الدقة قد يسرع العملية
        timeLimit: const Duration(seconds: 15), // تحديد مهلة 15 ثانية
      );
      print("--- DEBUG: Position received: ${position.latitude}, ${position.longitude} ---");

      // 3. تحويل الإحداثيات إلى عنوان نصي
      print("--- DEBUG: Getting placemarks from coordinates... ---");
      // هذه هي الخطوة الأكثر احتمالاً للتسبب في التجميد
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
        // (اختياري) تحديد لغة العنوان
        // localeIdentifier: "ar_YE",
      );
      print("--- DEBUG: Placemarks received. Count: ${placemarks.length} ---");

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        print("--- DEBUG: Placemark details: ${place.locality}, ${place.street}, ${place.subLocality} ---");
        // 4. ملء الحقول تلقائياً
        setState(() {
          _cityController.text = place.locality ?? ''; // استخدام قيمة فارغة بدلاً من 'غير معروف'
          _addressController.text =
          '${place.street ?? ''}${place.street != null ? ', ' : ''}${place.subLocality ?? ''}${place.subLocality != null ? ', ' : ''}${place.administrativeArea ?? ''}';
          print("--- DEBUG: Text fields updated. ---");
        });
      } else {
        print("--- DEBUG: No placemarks found for coordinates. ---");
      }
    } catch (e) {
      print("*** ERROR in _getCurrentLocation: ${e.toString()} ***"); // طباعة الخطأ
      if (mounted) { // التحقق قبل استخدام context
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل تحديد الموقع: ${e.toString().replaceFirst("Exception: ", "")}')),
        );
      }
    } finally {
      print("--- DEBUG: Exiting _getCurrentLocation ---"); // طباعة النهاية
      if (mounted) { // التحقق قبل استخدام setState
        setState(() { _isGettingLocation = false; });
      }
    }
  }
  // --- نهاية الدالة الجديدة ---

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      print('تم حفظ العنوان، ننتقل للدفع...');
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PaymentPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('عنوان التوصيل'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'أين تود استلام طلبك؟',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                // --- الزر الذكي الجديد ---
                if (_isGettingLocation)
                  const Center(child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ))
                else
                  OutlinedButton.icon(
                    onPressed: _getCurrentLocation,
                    icon: const Icon(Icons.my_location_rounded),
                    label: const Text('تحديد موقعي الحالي تلقائياً'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'أو أدخل العنوان يدوياً:',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),

                // ---
                // --- هذا هو الكود المُصحّح (بدون ...) ---
                // ---

                // --- حقل الاسم الكامل ---
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                const SizedBox(height: 16),

                // --- حقل رقم الهاتف ---
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الهاتف',
                    prefixIcon: Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                const SizedBox(height: 16),

                // --- حقل المدينة ---
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    labelText: 'المدينة',
                    prefixIcon: Icon(Icons.location_city_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                const SizedBox(height: 16),

                // --- حقل العنوان التفصيلي ---
                TextFormField(
                  controller: _addressController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'العنوان بالتفصيل (الحي، الشارع، رقم المنزل)',
                    prefixIcon: Icon(Icons.map_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null,
                ),
                const SizedBox(height: 32),

                // --- زر المتابعة ---
                ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontSize: 18, fontFamily: 'Cairo'),
                  ),
                  child: const Text('المتابعة إلى الدفع'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}