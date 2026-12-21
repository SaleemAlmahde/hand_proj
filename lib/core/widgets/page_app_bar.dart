import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/features/auth/presentation/providers/auth_provider.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'header_parts.dart';

// ═══════════════════════════════════════════════
// 1) الشاشات الجذرية: الرئيسية، المشاريع، تبرع، قناتي
// ═══════════════════════════════════════════════

class PageAppBar extends ConsumerWidget implements PreferredSizeWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authProvider);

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
                        logo ??
                            Image.asset(
                              'assets/images/logo_icon_only.png',
                              width: 44,
                              height: 44,
                              fit: BoxFit.contain,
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
                    onPressed: onAccountPressed ??
                        () {
                          if (authState.isAuthenticated) {
                            context.push('/auth/account');
                          } else {
                            context.push('/auth/login');
                          }
                        },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAccountSheet(
    BuildContext context,
    WidgetRef ref,
    AuthState authState,
  ) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final user = authState.user;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFFE0F7F6),
                      child: Icon(
                        Icons.person,
                        color: Color(0xFF167279),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? '',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF167279),
                            ),
                          ),
                          if ((user?.email ?? user?.phone) != null)
                            Text(
                              user?.email ?? user?.phone ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF59797B),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.of(sheetCtx).pop();
                    await ref.read(authProvider.notifier).logout();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(isAr ? 'تسجيل الخروج' : 'Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFBA1A1A),
                    side: const BorderSide(color: Color(0xFFBA1A1A)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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

  void _showAccountSheet(
    BuildContext context,
    WidgetRef ref,
    AuthState authState,
  ) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final user = authState.user;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFFE0F7F6),
                      child: Icon(
                        Icons.person,
                        color: Color(0xFF167279),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? '',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF167279),
                            ),
                          ),
                          if ((user?.email ?? user?.phone) != null)
                            Text(
                              user?.email ?? user?.phone ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF59797B),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.of(sheetCtx).pop();
                    await ref.read(authProvider.notifier).logout();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(isAr ? 'تسجيل الخروج' : 'Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFBA1A1A),
                    side: const BorderSide(color: Color(0xFFBA1A1A)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }

  void _showAccountSheet(
    BuildContext context,
    WidgetRef ref,
    AuthState authState,
  ) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final user = authState.user;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFFE0F7F6),
                      child: Icon(
                        Icons.person,
                        color: Color(0xFF167279),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? '',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF167279),
                            ),
                          ),
                          if ((user?.email ?? user?.phone) != null)
                            Text(
                              user?.email ?? user?.phone ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF59797B),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.of(sheetCtx).pop();
                    await ref.read(authProvider.notifier).logout();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(isAr ? 'تسجيل الخروج' : 'Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFBA1A1A),
                    side: const BorderSide(color: Color(0xFFBA1A1A)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
