import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/localization/locale_provider.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

// ═══════════════════════════════════════════════
// الرئيسية: ملفك كما هو
// ═══════════════════════════════════════════════

class HomeAppBar extends StatelessWidget {
  final String? subtitle;

  const HomeAppBar({super.key, this.subtitle});

  static const Color primary = Color(0xFF0E7C86);
  static const Color titleColor = Color(0xFF1F2D3D);
  static const Color subtitleColor = Color(0xFF8A94A0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final effectiveSubtitle = (subtitle != null && subtitle!.trim().isNotEmpty)
        ? subtitle!
        : l10n.organizationSubtitle;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _RightColumn(
              organizationName: l10n.organizationName,
              subtitle: effectiveSubtitle,
            ),
          ),
          const SizedBox(width: 12),
          const _LogoBlock(),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// باقي الشاشات: الشعار يسار، العنوان وسط،
// مجموعة الأزرار يمين
// ═══════════════════════════════════════════════

class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.showBack = true,
    this.onBack,
  }) : assert(
         title == null || titleWidget == null,
         'مرّر title أو titleWidget وليس الاثنين.',
       );

  /// عنوان نصي موحّد الشكل. null = بلا عنوان (يوضع العنوان في الجسم).
  final String? title;

  /// بديل للحالات المركبة فقط (مثل المحادثة).
  final Widget? titleWidget;

  /// الافتراضي true. الشاشات الجذرية وشاشات النتيجة تمرر false.
  final bool showBack;

  /// سلوك رجوع مخصص. الافتراضي: pop إن أمكن، وإلا go('/').
  final VoidCallback? onBack;

  // الجهة اليمنى (start) = 16 - 6، لأن 6 منها صارت منطقة لمس للأزرار.
  // الأيقونات تبقى على بعد 16 من الحافة كما في الرئيسية.
  static const EdgeInsetsDirectional _padding = EdgeInsetsDirectional.fromSTEB(
    10,
    8,
    16,
    12,
  );
  static const double _contentHeight = 72;

  @override
  Size get preferredSize => Size.fromHeight(_padding.vertical + _contentHeight);

  @override
  Widget build(BuildContext context) {
    final Widget? middle =
        titleWidget ??
        (title == null
            ? null
            : Text(
                title!,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: HomeAppBar.titleColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ));

    return SafeArea(
      bottom: false,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Padding(
          padding: _padding,
          child: SizedBox(
            height: _contentHeight,
            // NavigationToolbar تضع العنوان في منتصف الشريط فعليًا،
            // والشعار ومجموعة الأزرار في منتصفه عموديًا.
            child: NavigationToolbar(
              centerMiddle: true,
              middleSpacing: 12,
              leading: _PageActions(
                showBack: showBack,
                onBack: onBack ?? () => _defaultBack(context),
              ),
              middle: middle,
              trailing: const _LogoBlock(compact: true),
            ),
          ),
        ),
      ),
    );
  }

  static void _defaultBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/'); // TODO: مسار الرئيسية الفعلي
    }
  }
}

/// مجموعة أزرار الشاشات الداخلية:
/// - مع الرجوع: الصف الأول [رجوع، حساب]، والثاني [لغة].
/// - بدونه: صف واحد [حساب، لغة] في منتصف الشريط.
class _PageActions extends StatelessWidget {
  const _PageActions({required this.showBack, this.onBack});

  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    const account = Icon(Icons.person, size: 28, color: HomeAppBar.primary);
    final l10n = AppLocalizations.of(context);

    // بدون رجوع: صف واحد، المسافات المرئية كما في الرئيسية (10 بين الحساب واللغة).
    if (!showBack) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HitBox(
            label: l10n.myAccount, // TODO: ترجمة
            padding: EdgeInsetsDirectional.fromSTEB(6, 4, 6, 4),
            onTap: null, // TODO: فتح شاشة الحساب
            child: account,
          ),
          _HitBox(
            label: l10n.changeLanguage, // TODO: ترجمة
            padding: EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
            onTap: null, // TODO: منطق اللغة لاحقًا
            child: _LanguageChip(),
          ),
        ],
      );
    }

    // مع رجوع: الصف الأول [رجوع، حساب]، والثاني [لغة].
    // المسافات المرئية: رجوع↔حساب = 6+4 = 10، بين الصفين = 4+4 = 8.
    // أيقونة الرجوع وحافة زر اللغة على نفس الخط (6 من بداية المجموعة)،
    // ونهاية زر اللغة تقابل نهاية أيقونة الحساب.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HitBox(
              label: l10n.back, // TODO: ترجمة
              padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 6, 4),
              onTap: onBack,
              // arrow_back تنعكس تلقائيًا مع الاتجاه (RTL: السهم لليمين)
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 28,
                color: HomeAppBar.primary,
              ),
            ),
            _HitBox(
              label: l10n.myAccount, // TODO: ترجمة
              padding: EdgeInsetsDirectional.fromSTEB(4, 4, 6, 4),
              onTap: null, // TODO: فتح شاشة الحساب
              child: account,
            ),
          ],
        ),
        _HitBox(
          label: l10n.changeLanguage, // TODO: ترجمة
          padding: EdgeInsetsDirectional.fromSTEB(6, 4, 6, 4),
          onTap: null, // TODO: منطق اللغة لاحقًا
          child: _LanguageChip(),
        ),
      ],
    );
  }
}

/// يوسّع منطقة اللمس بحشوة داخل التخطيط، والمظهر لا يتغير.
class _HitBox extends StatelessWidget {
  const _HitBox({
    required this.label,
    required this.padding,
    required this.child,
    this.onTap,
  });

  final String label;
  final EdgeInsetsGeometry padding;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// الأجزاء المشتركة: ملفك كما هو
// ═══════════════════════════════════════════════

class _RightColumn extends StatelessWidget {
  final String organizationName;
  final String subtitle;

  const _RightColumn({required this.organizationName, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _TopActionsRow(),
        const SizedBox(height: 16),
        _TitleBlock(organizationName: organizationName, subtitle: subtitle),
      ],
    );
  }
}

class _TopActionsRow extends StatelessWidget {
  const _TopActionsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        Icon(Icons.person, size: 28, color: HomeAppBar.primary),
        SizedBox(width: 10),
        _LanguageChip(),
      ],
    );
  }
}

class _LanguageChip extends ConsumerWidget {
  const _LanguageChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isArabic = locale.languageCode == 'ar';
    final l10n = AppLocalizations.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        ref.read(localeProvider.notifier).toggleLocale();
      },
      child: Semantics(
        button: true,
        label: isArabic
            ? l10n.changeLanguageToEnglish
            : l10n.changeLanguageToArabic,
        child: Container(
          height: 28,
          decoration: BoxDecoration(
            border: Border.all(color: HomeAppBar.primary, width: 1.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8 - 1.3), // = 6.7
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: double.infinity,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  color: isArabic ? Colors.white : HomeAppBar.primary,
                  child: Text(
                    'EN',
                    style: TextStyle(
                      color: isArabic ? HomeAppBar.primary : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  width: 28,
                  height: double.infinity,
                  alignment: Alignment.center,
                  color: isArabic ? HomeAppBar.primary : Colors.white,
                  child: Text(
                    'ع',
                    style: TextStyle(
                      color: isArabic ? Colors.white : HomeAppBar.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  final String organizationName;
  final String subtitle;

  const _TitleBlock({required this.organizationName, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          organizationName,
          style: const TextStyle(
            color: HomeAppBar.titleColor,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            color: HomeAppBar.subtitleColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _LogoBlock extends StatelessWidget {
  const _LogoBlock({this.compact = false});

  /// false = الرئيسية (84)، true = باقي الشاشات (48).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double size = compact ? 48 : 84;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: HomeAppBar.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.handshake_rounded,
            color: Colors.white,
            size: compact ? 26 : 46,
          ),
        ),
        SizedBox(height: compact ? 3 : 4),
        Text(
          'HiHFAD',
          // الشعار لا يتكبر مع إعدادات الخط حتى لا يكسر الارتفاع
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: HomeAppBar.primary,
            fontSize: compact ? 13 : 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════
// أمثلة الاستخدام
// ═══════════════════════════════════════════════
//
// // الرئيسية
// const HomeAppBar()
//
// // صفحة داخلية: رجوع + عنوان وسط
// const PageAppBar(title: 'تفاصيل المشروع')
//
// // صفحة جذرية (تبويب): بلا رجوع
// const PageAppBar(title: 'المشاريع', showBack: false)
//
// // بلا عنوان في الشريط (العنوان يوضع في جسم الصفحة)
// const PageAppBar(showBack: false)
//
// // نجاح أو فشل التبرع: بلا رجوع
// const PageAppBar(title: 'تمت العملية', showBack: false)
//
// // رجوع مخصص
// PageAppBar(title: 'الدفع', onBack: () => context.go('/projects'))
//
// // عنوان مركب (المحادثة)
// PageAppBar(titleWidget: ChatTitle(...))
