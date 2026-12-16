import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // ألوان الهوية الرسمية (HIHFAD)
  static const turquoise = Color(0xFF00CBC4);
  static const darkTeal = Color(0xFF167279);
  static const lime = Color(0xFFB9D435);

  // الأسطح والخلفيات
  static const background = Color(0xFFF4F9F9);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFEDF6F6); // لبطاقات المواقع والاقتباسات
  static const turquoiseSoft = Color(0xFFD6F4F3); // لخلفية التبويب النشط والأيقونات

  // النصوص والحدود
  static const onAccent = Color(0xFF101C1D);
  static const textSecondary = Color(0xFF5A7476); // للوصف والتواريخ والأيقونات غير النشطة
  static const border = Color(0xFFDDEAEA);
}
