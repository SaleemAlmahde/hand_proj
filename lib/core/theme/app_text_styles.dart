import 'package:material_ui/material_ui.dart';

abstract final class AppTextStyles {
  static const uiFont = 'IBM Plex Sans Arabic';
  static const _readingFont = 'Amiri'; // أو 'Amiri Quran' بعد اختباره على جهاز فعلي
  static const _readingFallback = [uiFont];

  // أرقام المؤشرات البارزة (مثل 900 ألف، 32 ألف).
  static const headlineMedium = TextStyle(
    fontFamily: uiFont,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 28 / 22,
  );

  // عنوان الشاشة الرئيسي.
  static const headlineSmall = TextStyle(
    fontFamily: _readingFont,
    fontFamilyFallback: _readingFallback,
    fontSize: 22,
    fontWeight: FontWeight.w400,
    height: 30 / 22,
  );

  // عناوين الأقسام.
  static const titleLarge = TextStyle(
    fontFamily: _readingFont,
    fontFamilyFallback: _readingFallback,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 26 / 18,
  );

  // عناوين البطاقات والقوائم.
  static const titleMedium = TextStyle(
    fontFamily: uiFont,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 22 / 15,
  );

  // الفقرات الطويلة، مثل تفاصيل القصة.
  static const bodyLarge = TextStyle(
    fontFamily: _readingFont,
    fontFamilyFallback: _readingFallback,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 27 / 15,
  );

  // الوصف والفقرات العادية.
  static const bodyMedium = TextStyle(
    fontFamily: _readingFont,
    fontFamilyFallback: _readingFallback,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 23 / 15,
  );

  // النصوص المساندة أسفل البطاقات والتواريخ (خط UI أوضح بحجم 12).
  static const bodySmall = TextStyle(
    fontFamily: uiFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 18 / 12,
  );

  // نص الأزرار الرئيسية.
  static const labelLarge = TextStyle(
    fontFamily: uiFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
  );

  // الشارات، وتبديل اللغة، وروابط «عرض الكل».
  static const labelMedium = TextStyle(
    fontFamily: uiFont,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
  );

  // الأوقات في المحادثة والنصوص المصغّرة.
  static const labelSmall = TextStyle(
    fontFamily: uiFont,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 14 / 11,
  );

  static const textTheme = TextTheme(
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
