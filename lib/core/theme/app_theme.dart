import 'package:flutter/material.dart';

class AppTheme {
  static final Color _primaryColor = Colors.teal; // تعريف اللون الأساسي مرة واحدة

  // --- 1. الثيم المضيء (Light Theme - النسخة المصححة) ---
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: _primaryColor,
      colorScheme: ColorScheme.light( // استخدام ColorScheme لتحديد الألوان
        primary: _primaryColor,
        secondary: _primaryColor, // يمكنك اختيار لون ثانوي مختلف
      ),
      scaffoldBackgroundColor: Colors.grey[100],
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        iconTheme: IconThemeData(color: Colors.black),
      ),
      textTheme: _buildTextTheme(ThemeData.light().textTheme, Colors.black87, Colors.black), // استدعاء دالة مشتركة
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 18, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _primaryColor,
          side: BorderSide(color: _primaryColor.withAlpha(128)), // استخدام withAlpha
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 18, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.grey[100],
        selectedColor: _primaryColor,
        labelStyle: const TextStyle(color: Colors.black, fontFamily: 'Cairo'),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontFamily: 'Cairo'), // للمختار
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      // Set the default fontFamily for the entire theme
      fontFamily: 'Cairo',
    );
  }

  // --- 2. الثيم الداكن (Dark Theme - النسخة المصححة) ---
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: _primaryColor,
      colorScheme: ColorScheme.dark( // استخدام ColorScheme للداكن
        primary: _primaryColor,
        secondary: _primaryColor,
        surface: const Color(0xFF1E1E1E), // لون الخلفيات الفرعية
        background: const Color(0xFF121212), // لون الخلفية الرئيسي
      ),
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      textTheme: _buildTextTheme(ThemeData.dark().textTheme, Colors.grey[300]!, Colors.white), // استدعاء دالة مشتركة
      inputDecorationTheme: InputDecorationTheme(
        fillColor: Colors.grey[850],
        filled: true,
        hintStyle: TextStyle(color: Colors.grey[600]),
        labelStyle: TextStyle(color: Colors.grey[400]),
        prefixIconColor: Colors.grey[400],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryColor),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 18, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.grey[300],
          side: BorderSide(color: Colors.grey[700]!),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 18, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.grey[800],
        selectedColor: _primaryColor,
        labelStyle: TextStyle(color: Colors.grey[300], fontFamily: 'Cairo'),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontFamily: 'Cairo'), // للمختار
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerColor: Colors.grey[800],
      cardColor: const Color(0xFF1E1E1E),
      // Set the default fontFamily for the entire theme
      fontFamily: 'Cairo',
    );
  }

  // --- 3. دالة مشتركة لبناء TextTheme ---
  static TextTheme _buildTextTheme(TextTheme base, Color bodyColor, Color displayColor) {
    return base.copyWith(
      displayLarge: const TextStyle(fontFamily: 'Cairo', fontSize: 34, fontWeight: FontWeight.bold),
      displayMedium: const TextStyle(fontFamily: 'Cairo', fontSize: 28, fontWeight: FontWeight.bold),
      displaySmall: const TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.bold),
      headlineLarge: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.bold),
      headlineMedium: const TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.bold),
      headlineSmall: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.bold),
      titleLarge: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
      titleMedium: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold),
      titleSmall: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold),
      bodyLarge: const TextStyle(fontFamily: 'Cairo', fontSize: 16),
      bodyMedium: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
      labelLarge: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
    ).apply( // تطبيق الألوان الأساسية
      bodyColor: bodyColor,
      displayColor: displayColor,
    );
  }
}