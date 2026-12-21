import 'package:hand_proj/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.darkTeal,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.darkTeal,
          onPrimary: AppColors.surface,
          secondary: AppColors.turquoise,
          onSecondary: AppColors.onAccent,
          secondaryContainer: AppColors.turquoiseSoft,
          onSecondaryContainer: AppColors.darkTeal,
          tertiary: AppColors.lime,
          onTertiary: AppColors.onAccent,
          surface: AppColors.surface,
          surfaceContainerLow: AppColors.surfaceSoft,
          onSurface: AppColors.darkTeal,
          onSurfaceVariant: AppColors.textSecondary,
          outlineVariant: AppColors.border,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTextStyles.uiFont,
      textTheme: AppTextStyles.textTheme.copyWith(
        bodySmall: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkTeal,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      splashColor: AppColors.turquoise.withValues(alpha: 0.18),
      highlightColor: AppColors.turquoise.withValues(alpha: 0.10),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          overlayColor: AppColors.turquoise.withValues(alpha: 0.22),
          animationDuration: const Duration(milliseconds: 180),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          overlayColor: AppColors.turquoise.withValues(alpha: 0.16),
          animationDuration: const Duration(milliseconds: 180),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.darkTeal,
          foregroundColor: AppColors.surface,
          overlayColor: AppColors.turquoise.withValues(alpha: 0.22),
          animationDuration: const Duration(milliseconds: 180),
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.turquoise, width: 1.5),
        ),
      ),
    );
  }
}
