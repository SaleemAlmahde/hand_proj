import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/localization/locale_provider.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// رجوع آمن: يعمل pop إذا أمكن، وإلا يعود للرئيسية.
void defaultHeaderBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/');
  }
}

/// الزر الدائري الزجاجي (للرجوع، الحساب، المشاركة).
class HeaderCircleButton extends StatelessWidget {
  const HeaderCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: Ink(
        width: 40,
        height: 40,
        decoration: ShapeDecoration(
          color: colors.surface.withValues(alpha: 0.85),
          shape: CircleBorder(side: BorderSide(color: colors.surface)),
          shadows: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.12),
              offset: const Offset(0, 4),
              blurRadius: 14,
              spreadRadius: -4,
            ),
          ],
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Center(
            child: Icon(icon, size: 20, color: colors.primary),
          ),
        ),
      ),
    );
  }
}

/// كبسولة تبديل اللغة (AR / EN) المربوطة بـ localeProvider.
class HeaderLanguagePill extends ConsumerWidget {
  const HeaderLanguagePill({
    super.key,
    this.arabicLabel = 'AR',
    this.englishLabel = 'EN',
    this.elevated = false,
  });

  final String arabicLabel;
  final String englishLabel;

  /// true عند استخدامها منفردة فوق الخلفية (مثل قصص النجاح).
  final bool elevated;

  static const _pill = StadiumBorder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final isArabicSelected = ref.watch(localeProvider).languageCode == 'ar';

    return Ink(
      decoration: ShapeDecoration(
        color: colors.surface.withValues(alpha: elevated ? 0.85 : 0.70),
        shape: StadiumBorder(side: BorderSide(color: colors.surface)),
        shadows: elevated
            ? [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.12),
                  offset: const Offset(0, 4),
                  blurRadius: 14,
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _tab(
              context,
              label: arabicLabel,
              semanticsLabel: l10n.changeLanguageToArabic,
              selected: isArabicSelected,
              onTap: () {
                if (!isArabicSelected) {
                  ref.read(localeProvider.notifier).toggleLocale();
                }
              },
            ),
            _tab(
              context,
              label: englishLabel,
              semanticsLabel: l10n.changeLanguageToEnglish,
              selected: !isArabicSelected,
              onTap: () {
                if (isArabicSelected) {
                  ref.read(localeProvider.notifier).toggleLocale();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(
    BuildContext context, {
    required String label,
    required String semanticsLabel,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      child: Ink(
        decoration: ShapeDecoration(
          color: selected ? colors.primary : null,
          shape: _pill,
        ),
        child: InkWell(
          customBorder: _pill,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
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
