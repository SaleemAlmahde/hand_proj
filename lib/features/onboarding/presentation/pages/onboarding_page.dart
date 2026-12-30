import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/theme/app_system_ui.dart';
import 'package:hand_proj/core/widgets/header_parts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../l10n/generated/app_localizations.dart';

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
    'assets/images/onboarding_1.png',
    'assets/images/onboarding_2.webp',
    'assets/images/onboarding_3.webp',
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
        precacheImage(AssetImage(asset), context, onError: (_, _) {});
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

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;
    _isCompleting = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(OnboardingPage.seenKey, true);
    } finally {
      if (mounted) {
        context.go('/home');
      }
    }
  }

  double _waveHeightFor(double screenHeight) {
    const ratios = [0.46, 0.40, 0.34];
    final ratio = ratios[(_revealedCount - 1).clamp(0, ratios.length - 1)];
    return (screenHeight * ratio).clamp(170.0, 380.0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final waveHeight = _waveHeightFor(screenHeight);
    final isLastStep = _revealedCount == _imageAssets.length;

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
      value: appSystemUiStyle(lightStatusBar: true),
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
                  // خط/شريط تركوازي عضوي رفيع يتداخل بنعومة بين الصورة والخلفية
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _WaveAccentPainter(color: _turquoise),
                      ),
                    ),
                  ),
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
                              errorBuilder: (_, _, _) => _ImageFallback(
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
                              colors: [Color(0x8A000000), Colors.transparent],
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 48,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Color(0x66167279)],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // الشريط العلوي: مبدّل اللغة في النهاية فقط
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Material(
                      type: MaterialType.transparency,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            16,
                            12,
                            16,
                            8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [HeaderLanguagePill(elevated: true)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // مؤشر التقدّم المتقطّع (3 أقسام مثل الريلز)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 2),
              child: _SegmentedProgressBar(
                count: _imageAssets.length,
                revealedCount: _revealedCount,
                activeIndex: _activeIndex,
                activeColor: _darkTeal,
                completedColor: _turquoise.withValues(alpha: 0.55),
                inactiveColor: _darkTeal.withValues(alpha: 0.14),
                duration: _animDuration,
                curve: _animCurve,
              ),
            ),

            // 2. منطقة الكاردات (الأكورديون + توسيط عمودي + شبكة أمان ضد الـ Overflow)
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      12,
                      16,
                      8,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        // طرح الحشوة العلوية والسفلية (12 + 8 = 20) لمنع ظهور تمرير وهمي
                        minHeight: (constraints.maxHeight - 20).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < _revealedCount; i++) ...[
                            if (i > 0)
                              // وصلة خط عمودي رفيعة بين الكاردات بمحاذاة منتصف الأيقونة
                              const Padding(
                                padding: EdgeInsetsDirectional.only(start: 38),
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: SizedBox(
                                    width: 2,
                                    height: 16,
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
                  );
                },
              ),
            ),

            // 3. الأزرار السفلية الثابتة
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _OnboardingActionButton(
                      label: isLastStep
                          ? l10n.onboardingGetStarted
                          : l10n.onboardingNext,
                      onTap: _handleNext,
                    ),
                    const SizedBox(height: 6),
                    IgnorePointer(
                      ignoring: isLastStep,
                      child: ExcludeSemantics(
                        excluding: isLastStep,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 220),
                          curve: _animCurve,
                          opacity: isLastStep ? 0.0 : 1.0,
                          child: _OnboardingSecondaryButton(
                            // غيّره إلى l10n.onboardingSkip لاحقاً إذا قررتم إعادة تسميته «تخطي»
                            label: l10n.onboardingGetStarted,
                            onTap: _completeOnboarding,
                          ),
                        ),
                      ),
                    ),
                  ],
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
          color: isActive
              ? Colors.white
              : _OnboardingPageState._collapsedCardBg,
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
                    color: _OnboardingPageState._darkTeal.withValues(
                      alpha: 0.08,
                    ),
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
                horizontal: 16,
                vertical: isActive ? 20 : 14,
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
                        width: isActive ? 44 : 36,
                        height: isActive ? 44 : 36,
                        decoration: BoxDecoration(
                          color: data.badgeColor,
                          borderRadius: BorderRadius.circular(
                            isActive ? 14 : 11,
                          ),
                        ),
                        child: Icon(
                          data.icon,
                          color: data.iconColor,
                          size: isActive ? 22 : 19,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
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
                                    : _OnboardingPageState._darkTeal.withValues(
                                        alpha: 0.78,
                                      ),
                                fontSize: isActive ? 17.5 : 15,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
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
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              data.description,
                              style: (textTheme.bodyMedium ?? const TextStyle())
                                  .copyWith(
                                    color: const Color(0xFF526668),
                                    fontSize: 14,
                                    height: 1.5,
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

class _SegmentedProgressBar extends StatelessWidget {
  const _SegmentedProgressBar({
    required this.count,
    required this.revealedCount,
    required this.activeIndex,
    required this.activeColor,
    required this.completedColor,
    required this.inactiveColor,
    required this.duration,
    required this.curve,
  });

  final int count;
  final int revealedCount;
  final int activeIndex;
  final Color activeColor;
  final Color completedColor;
  final Color inactiveColor;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 4.5,
                color: inactiveColor,
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedFractionallySizedBox(
                  duration: duration,
                  curve: curve,
                  widthFactor: i < revealedCount ? 1.0 : 0.0,
                  heightFactor: 1.0,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: curve,
                    decoration: BoxDecoration(
                      color: i == activeIndex ? activeColor : completedColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _OnboardingActionButton extends StatelessWidget {
  const _OnboardingActionButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _OnboardingPageState._darkTeal,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          height: 52,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSecondaryButton extends StatelessWidget {
  const _OnboardingSecondaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                    color: const Color(0xFF526668),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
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

class _WaveAccentPainter extends CustomPainter {
  const _WaveAccentPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // شريط أوضح وأسمك بانحناء عضوي (من ~5.5 بكسل في الطرف الأيمن إلى ~16 بكسل في أوسع نقطة)
    final path = Path()
      // الحافة العلوية (تتداخل بخفة داخل الصورة)
      ..moveTo(0, h - 34)
      ..quadraticBezierTo(w * 0.25, h - 5, w * 0.52, h - 21)
      ..quadraticBezierTo(w * 0.78, h - 35, w, h - 13.5)
      // الحافة السفلية (تنسدل على الخلفية البيضاء بسماكة متدرجة)
      ..lineTo(w, h - 8)
      ..quadraticBezierTo(w * 0.78, h - 25, w * 0.52, h - 5)
      ..quadraticBezierTo(w * 0.25, h + 7, 0, h - 18)
      ..close();

    // تغميق خفيف لدرجة التركواز ورفع الشفافية ليكون بارزاً دون أن يبدو باهتاً
    final richColor = Color.lerp(color, const Color(0xFF167279), 0.25)!;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        stops: const [0.0, 0.35, 0.75, 1.0],
        colors: [
          richColor.withValues(alpha: 0.55),
          richColor.withValues(alpha: 0.88),
          color.withValues(alpha: 0.75),
          color.withValues(alpha: 0.45),
        ],
      ).createShader(Rect.fromLTWH(0, h - 40, w, 52));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaveAccentPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
