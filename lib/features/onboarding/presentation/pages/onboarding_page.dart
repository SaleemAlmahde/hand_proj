import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../l10n/generated/app_localizations.dart';
// TODO: استورد locale_provider الخاص بكم هنا، مثلاً:
// import '../../../../core/localization/locale_provider.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  /// المفتاح المحفوظ في SharedPreferences لمعرفة إن كان المستخدم شاهد الشاشة من قبل.
  static const String seenKey = 'hasSeenOnboarding';

  /// دالة مساعدة تُستدعى من SplashScreen قبل التوجيه.
  static Future<bool> hasSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(seenKey) ?? false;
  }

  /// دالة مساعدة مفيدة أثناء التطوير لإعادة عرض الشاشة.
  static Future<void> resetSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(seenKey);
  }

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  // ألوان الهوية (يمكنك استبدالها لاحقاً بثوابت AppColors لديكم).
  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);
  static const Color _lime = Color(0xFFB9D435);
  static const Color _background = Color(0xFFFAFAFA);
  static const Color _collapsedCardBg = Color(0xFFF2F6F6);

  static const Duration _animDuration = Duration(milliseconds: 380);
  static const Curve _animCurve = Curves.easeOutCubic;

  /// ضع الصور الثلاث داخل assets/images/ (في حال غيابها يظهر بديل أنيق تلقائياً).
  static const List<String> _imageAssets = [
    'assets/images/onboarding_1.jpg',
    'assets/images/onboarding_2.jpg',
    'assets/images/onboarding_3.jpg',
  ];

  final ScrollController _scrollController = ScrollController();

  int _revealedCount = 1; // عدد الكاردات الظاهرة حتى الآن (1..3)
  int _activeIndex = 0; // الكارد المفتوح حالياً (0..2)
  bool _imagesPrecached = false;
  bool _isCompleting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imagesPrecached) {
      _imagesPrecached = true;
      for (final asset in _imageAssets) {
        precacheImage(AssetImage(asset), context, onError: (_, __) {});
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (_revealedCount < _imageAssets.length) {
      setState(() {
        _revealedCount++;
        _activeIndex = _revealedCount - 1;
      });
      // تمرير ناعم للأسفل على الشاشات القصيرة أو عند تكبير الخط.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        if (_scrollController.position.maxScrollExtent > 0) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: _animDuration,
            curve: _animCurve,
          );
        }
      });
    } else {
      _completeOnboarding();
    }
  }

  void _handleCardTap(int index) {
    if (index == _activeIndex) return;
    setState(() => _activeIndex = index);
  }

  void _toggleLanguage() {
    // TODO: اربط هذا السطر بدالة تبديل اللغة في locale_provider.dart، مثلاً:
    // ref.read(localeProvider.notifier).toggleLocale();
  }

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;
    _isCompleting = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(OnboardingPage.seenKey, true);
    } finally {
      if (mounted) {
        // عدّل '/' إذا كان مسار الرئيسية مختلفاً في app_router.dart (مثلاً '/home').
        context.go('/');
      }
    }
  }

  double _waveHeightFor(double screenHeight) {
    const ratios = [0.48, 0.42, 0.36];
    final ratio = ratios[(_revealedCount - 1).clamp(0, ratios.length - 1)];
    return (screenHeight * ratio).clamp(180.0, 400.0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final screenHeight = MediaQuery.sizeOf(context).height;
    final waveHeight = _waveHeightFor(screenHeight);
    final isLastStep = _revealedCount == _imageAssets.length;
    final progress = _revealedCount / _imageAssets.length;

    final steps = [
      _OnboardingStepData(
        title: l10n.onboardingStep1Title,
        description: l10n.onboardingStep1Description,
        imageAsset: _imageAssets[0],
        icon: Icons.volunteer_activism_rounded,
        badgeColor: _darkTeal,
        iconColor: Colors.white,
      ),
      _OnboardingStepData(
        title: l10n.onboardingStep2Title,
        description: l10n.onboardingStep2Description,
        imageAsset: _imageAssets[1],
        icon: Icons.public_rounded,
        badgeColor: _turquoise,
        iconColor: Colors.white,
      ),
      _OnboardingStepData(
        title: l10n.onboardingStep3Title,
        description: l10n.onboardingStep3Description,
        imageAsset: _imageAssets[2],
        icon: Icons.forum_rounded,
        badgeColor: _lime,
        iconColor: _darkTeal, // تباين عالٍ فوق اللون الليموني
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _background,
        body: Column(
          children: [
            // 1. الصورة العلوية بالموجة المتقلّصة + الشريط العلوي
            AnimatedContainer(
              duration: _animDuration,
              curve: _animCurve,
              height: waveHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipPath(
                    clipper: const _WaveClipper(),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedSwitcher(
                          duration: _animDuration,
                          switchInCurve: _animCurve,
                          switchOutCurve: _animCurve,
                          child: SizedBox.expand(
                            key: ValueKey(steps[_activeIndex].imageAsset),
                            child: Image.asset(
                              steps[_activeIndex].imageAsset,
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, -0.25),
                              errorBuilder: (_, __, ___) => _ImageFallback(
                                icon: steps[_activeIndex].icon,
                                accent: steps[_activeIndex].badgeColor,
                              ),
                            ),
                          ),
                        ),
                        // تدرج داكن خفيف في الأعلى لضمان وضوح شريط الحالة والأزرار
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.0, 0.35],
                              colors: [
                                Color(0x8A000000),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // الشريط العلوي: تخطي في البداية + مبدّل اللغة في النهاية
                  SafeArea(
                    bottom: false,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          8,
                          16,
                          0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IgnorePointer(
                              ignoring: isLastStep,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 220),
                                opacity: isLastStep ? 0 : 1,
                                child: _GlassSkipButton(
                                  label: l10n.onboardingSkip,
                                  onTap: _completeOnboarding,
                                ),
                              ),
                            ),
                            _GlassLanguagePill(
                              isArabic: isArabic,
                              onTap: _toggleLanguage,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. منطقة الكاردات (الأكورديون + شبكة أمان ضد الـ Overflow)
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < _revealedCount; i++) ...[
                      if (i > 0)
                        // وصلة خط عمودي رفيعة بين الكاردات بمحاذاة منتصف الأيقونة
                        const Padding(
                          padding: EdgeInsetsDirectional.only(start: 35),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: SizedBox(
                              width: 2,
                              height: 10,
                              child: ColoredBox(color: Color(0x33167279)),
                            ),
                          ),
                        ),
                      TweenAnimationBuilder<double>(
                        key: ValueKey('onboarding_card_$i'),
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: _animDuration,
                        curve: _animCurve,
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 18 * (1 - value)),
                              child: child,
                            ),
                          );
                        },
                        child: _OnboardingCard(
                          data: steps[i],
                          isActive: i == _activeIndex,
                          onTap: () => _handleCardTap(i),
                          duration: _animDuration,
                          curve: _animCurve,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // 3. الزر السفلي الثابت مع إطار التقدّم
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 16),
                child: _ProgressActionButton(
                  label: isLastStep
                      ? l10n.onboardingGetStarted
                      : l10n.onboardingNext,
                  showArrow: !isLastStep,
                  progress: progress,
                  onTap: _handleNext,
                  duration: _animDuration,
                  curve: _animCurve,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStepData {
  const _OnboardingStepData({
    required this.title,
    required this.description,
    required this.imageAsset,
    required this.icon,
    required this.badgeColor,
    required this.iconColor,
  });

  final String title;
  final String description;
  final String imageAsset;
  final IconData icon;
  final Color badgeColor;
  final Color iconColor;
}

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({
    required this.data,
    required this.isActive,
    required this.onTap,
    required this.duration,
    required this.curve,
  });

  final _OnboardingStepData data;
  final bool isActive;
  final VoidCallback onTap;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: !isActive,
      selected: isActive,
      child: AnimatedContainer(
        duration: duration,
        curve: curve,
        decoration: BoxDecoration(
          color: isActive ? Colors.white : _OnboardingPageState._collapsedCardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isActive
                ? _OnboardingPageState._turquoise
                : const Color(0x14167279),
            width: isActive ? 1.5 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: _OnboardingPageState._darkTeal.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: AnimatedPadding(
              duration: duration,
              curve: curve,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 14,
                vertical: isActive ? 16 : 11,
              ),
              child: Row(
                crossAxisAlignment: isActive
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  // عرض ثابت 44 لتبقى الأيقونة والخط العمودي على نفس المحور عند الانكماش
                  SizedBox(
                    width: 44,
                    child: Center(
                      child: AnimatedContainer(
                        duration: duration,
                        curve: curve,
                        width: isActive ? 44 : 34,
                        height: isActive ? 44 : 34,
                        decoration: BoxDecoration(
                          color: data.badgeColor,
                          borderRadius: BorderRadius.circular(isActive ? 14 : 11),
                        ),
                        child: Icon(
                          data.icon,
                          color: data.iconColor,
                          size: isActive ? 22 : 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: duration,
                          curve: curve,
                          style: (textTheme.titleMedium ?? const TextStyle())
                              .copyWith(
                            color: isActive
                                ? _OnboardingPageState._darkTeal
                                : _OnboardingPageState._darkTeal
                                    .withValues(alpha: 0.78),
                            fontSize: isActive ? 16.5 : 14.5,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                          ),
                          child: Text(
                            data.title,
                            maxLines: isActive ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        AnimatedCrossFade(
                          duration: duration,
                          sizeCurve: curve,
                          firstCurve: curve,
                          secondCurve: curve,
                          crossFadeState: isActive
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          firstChild: const SizedBox(
                            width: double.infinity,
                            height: 0,
                          ),
                          secondChild: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              data.description,
                              style: (textTheme.bodyMedium ?? const TextStyle())
                                  .copyWith(
                                color: const Color(0xFF526668),
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _ProgressActionButton extends StatelessWidget {
  const _ProgressActionButton({
    required this.label,
    required this.showArrow,
    required this.progress,
    required this.onTap,
    required this.duration,
    required this.curve,
  });

  final String label;
  final bool showArrow;
  final double progress;
  final VoidCallback onTap;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress),
      duration: duration,
      curve: curve,
      builder: (context, animatedProgress, child) {
        return CustomPaint(
          painter: _ProgressBorderPainter(
            progress: animatedProgress,
            activeColor: _OnboardingPageState._turquoise,
            trackColor: _OnboardingPageState._darkTeal.withValues(alpha: 0.14),
            strokeWidth: 2.5,
          ),
          child: child,
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(4.5),
        child: Material(
          color: _OnboardingPageState._darkTeal,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            child: Container(
              height: 50,
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Row(
                  key: ValueKey(label),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (showArrow) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_rounded, // ينعكس تلقائياً في RTL
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBorderPainter extends CustomPainter {
  const _ProgressBorderPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final drawSize = Size(size.width - strokeWidth, size.height - strokeWidth);
    final radius = drawSize.height / 2;

    canvas.save();
    canvas.translate(inset, inset);

    final path = _buildPathFromTopCenter(drawSize, radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawPath(path, trackPaint);

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final clamped = progress.clamp(0.0, 1.0);
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * clamped), activePaint);
    }

    canvas.restore();
  }

  Path _buildPathFromTopCenter(Size size, double radius) {
    final r = radius.clamp(0.0, math.min(size.width, size.height) / 2);
    final w = size.width;
    final h = size.height;

    return Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: Radius.circular(r))
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..close();
  }

  @override
  bool shouldRepaint(covariant _ProgressBorderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _GlassSkipButton extends StatelessWidget {
  const _GlassSkipButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Material(
                color: Colors.white.withValues(alpha: 0.85),
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: _OnboardingPageState._darkTeal,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

class _GlassLanguagePill extends StatelessWidget {
  const _GlassLanguagePill({required this.isArabic, required this.onTap});

  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // ترتيب EN يساراً و ع يميناً ثابت (LTR) بغض النظر عن لغة التطبيق.
    return Semantics(
      button: true,
      selected: isArabic,
      label: isArabic ? 'Switch language to English' : 'تبديل اللغة إلى العربية',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Center(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Material(
                  color: Colors.white.withValues(alpha: 0.85),
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LangChip(label: 'EN', selected: !isArabic),
                          const SizedBox(width: 2),
                          _LangChip(label: 'ع', selected: isArabic),
                        ],
                      ),
                    ),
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

class _LangChip extends StatelessWidget {
  const _LangChip({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 28,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? _OnboardingPageState._darkTeal : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : _OnboardingPageState._darkTeal,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          height: 1.1,
        ),
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  const _WaveClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 28)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height,
        size.width * 0.52,
        size.height - 16,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height - 32,
        size.width,
        size.height - 12,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback({required this.icon, required this.accent});

  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _OnboardingPageState._darkTeal,
            Color.lerp(_OnboardingPageState._darkTeal, accent, 0.35)!,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 72,
          color: Colors.white.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}
