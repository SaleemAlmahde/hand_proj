import 'package:material_ui/material_ui.dart';

/// مصدر الألوان الوحيد في التطبيق. لا تكتب Color(0xFF...) خارج هذا الملف.
abstract final class AppColors {
  // ===========================================================
  // ألوان الهوية: من وثيقة المتطلبات (HIHFAD) - لا تغيّر قيمها
  // ===========================================================

  /// Turquoise RGB(0, 203, 196): الشعار والعناصر البارزة على الأبيض.
  static const Color turquoise = Color(0xFF00CBC4);

  /// Dark Teal RGB(22, 114, 121): النصوص والعناوين.
  static const Color darkTeal = Color(0xFF167279);

  /// Lime RGB(185, 212, 53): تمييز ثانوي مثل حالة «موسمي».
  static const Color lime = Color(0xFFB9D435);

  // ===========================================================
  // من التصميم الحالي (ليست من الوثيقة) - تحافظ على مظهر الشاشات
  // ===========================================================

  /// اللون الأساسي في الشريط والأزرار والشارات الآن.
  /// قريب من darkTeal لكنه ليس نفسه. القرار: إما إبقاؤه أو استبداله بـ darkTeal.
  static const Color primary = Color(0xFF0E7C86);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF1F2D3D);
  static const Color textBody = Color(0xFF4A5663);
  static const Color textMuted = Color(0xFF8A94A0);

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE6EAEE);
  static const Color divider = Color(0xFFE6EAEE);
  static const Color placeholder = Color(0xFFDDE4E8);

  // ===========================================================
  // حالات المشروع (جار / مكتمل / موسمي)
  // ===========================================================

  /// في التصميم الحالي «جار» و«مكتمل» بنفس اللون.
  static const Color statusOngoing = primary;
  static const Color statusCompleted = primary;
  static const Color statusSeasonal = lime;

  /// نص فوق Lime. الأبيض لا يصلح (تباين 1.68).
  static const Color onLime = Color(0xFF1F2D3D);
}
