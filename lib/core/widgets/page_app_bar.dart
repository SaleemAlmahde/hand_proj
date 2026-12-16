import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'header_parts.dart';

// ═══════════════════════════════════════════════
// 1) الشاشات الجذرية: الرئيسية، المشاريع، تبرع، قناتي
// ═══════════════════════════════════════════════

class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageAppBar({
    super.key,
    this.brandName,
    this.brandSubtitle = 'HiHFAD',
    this.logo,
    this.onAccountPressed,
  });

  final String? brandName;
  final String brandSubtitle;
  final Widget? logo;
  final VoidCallback? onAccountPressed;

  static const double _barHeight = 63;

  @override
  Size get preferredSize => const Size.fromHeight(_barHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = AppLocalizations.of(context);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor.withValues(alpha: 0.80),
          border: Border(
            bottom: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.60),
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _barHeight),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 9),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Ink(
                          width: 40,
                          height: 40,
                          decoration: ShapeDecoration(
                            color: colors.primary,
                            shape: CircleBorder(
                              side: BorderSide(
                                color: colors.onPrimary.withValues(alpha: 0.40),
                              ),
                            ),
                            shadows: [
                              BoxShadow(
                                color: colors.primary.withValues(alpha: 0.22),
                                offset: const Offset(0, 6),
                                blurRadius: 16,
                                spreadRadius: -4,
                              ),
                            ],
                          ),
                          child: Center(
                            child: SizedBox.square(
                              dimension: 22,
                              child: logo ??
                                  Icon(
                                    Icons.handshake_rounded,
                                    size: 22,
                                    color: colors.onPrimary,
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                brandName ?? l10n.organizationName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelMedium?.copyWith(
                                  color: colors.primary,
                                  fontSize: 13,
                                  height: 1.25,
                                ),
                              ),
                              Text(
                                brandSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const HeaderLanguagePill(),
                  const SizedBox(width: 8),
                  HeaderCircleButton(
                    icon: Icons.person_outline,
                    tooltip: l10n.myAccount,
                    onPressed: onAccountPressed,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// 2) الشاشات الفرعية ذات العنوان: قصص النجاح، التقارير، الخريطة
// ═══════════════════════════════════════════════

class SubPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SubPageAppBar({
    super.key,
    required this.title,
    this.floating = false,
    this.showLanguageToggle = true,
    this.onBack,
  });

  final String title;

  /// true لشاشة الخريطة (كبسولة عائمة واحدة)، false لقصص النجاح والتقارير.
  final bool floating;
  final bool showLanguageToggle;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => Size.fromHeight(floating ? 72 : 64);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final handleBack = onBack ?? () => defaultHeaderBack(context);

    final content = Row(
      children: [
        if (floating)
          Tooltip(
            message: l10n.back,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: handleBack,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: colors.primary,
                ),
              ),
            ),
          )
        else
          HeaderCircleButton(
            icon: Icons.arrow_back_rounded,
            tooltip: l10n.back,
            onPressed: handleBack,
          ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(color: colors.primary),
          ),
        ),
        if (showLanguageToggle) ...[
          const SizedBox(width: 8),
          HeaderLanguagePill(elevated: !floating),
        ],
      ],
    );

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
          child: floating
              ? Ink(
                  decoration: ShapeDecoration(
                    color: colors.surface.withValues(alpha: 0.92),
                    shape: StadiumBorder(
                      side: BorderSide(color: colors.surface),
                    ),
                    shadows: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.14),
                        offset: const Offset(0, 6),
                        blurRadius: 20,
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 8, 6),
                    child: content,
                  ),
                )
              : content,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// 3) شاشات الصورة العلوية: تفاصيل المشروع، تفاصيل القصة
// ═══════════════════════════════════════════════

class OverlayAppBar extends StatelessWidget {
  const OverlayAppBar({
    super.key,
    this.onBack,
    this.trailing,
  });

  final VoidCallback? onBack;

  /// مثلاً زر المشاركة في تفاصيل المشروع.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              HeaderCircleButton(
                icon: Icons.arrow_back_rounded,
                tooltip: l10n.back,
                onPressed: onBack ?? () => defaultHeaderBack(context),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}





// // 1. الرئيسية أو المشاريع
// Scaffold(appBar: const PageAppBar(), body: ...)

// // 2. قصص النجاح
// Scaffold(appBar: SubPageAppBar(title: l10n.successStories), body: ...)

// // 3. الخريطة (الكبسولة العائمة فوق الخريطة)
// Scaffold(
//   extendBodyBehindAppBar: true,
//   appBar: SubPageAppBar(title: l10n.map, floating: true),
//   body: ...,
// )

// // 4. تفاصيل القصة (فوق الصورة داخل Stack)
// const Positioned(top: 0, left: 0, right: 0, child: OverlayAppBar())

// // 5. تفاصيل المشروع (رجوع + مشاركة فوق الصورة داخل Stack)
// Positioned(
//   top: 0,
//   left: 0,
//   right: 0,
//   child: OverlayAppBar(
//     trailing: HeaderCircleButton(
//       icon: Icons.share_outlined,
//       tooltip: l10n.share,
//       onPressed: _onShare,
//     ),
//   ),
// )
