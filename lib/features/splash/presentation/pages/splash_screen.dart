import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:hand_proj/features/onboarding/presentation/pages/onboarding_page.dart';

class _SplashTokens {
  _SplashTokens._();

  static const Color background = Color(0xFFF7FAFA);
  static const Color darkTeal = Color(0xFF167279);
  static const Color turquoise = Color(0xFF00CBC4);
  static const Color mutedText = Color(0xFF5E7F82);
  static const Color ringTrack = Color(0xFFE3EEEE);

  static const double haloSize = 208;
  static const double ringSize = 168;
  static const double ringStroke = 3;
  static const double glassCircleSize = 140;
  static const double logoSize = 72;

  static const Duration enterDuration = Duration(milliseconds: 400);
  static const Duration ringCycleDuration = Duration(milliseconds: 1200);
  static const Duration pulseDuration = Duration(milliseconds: 300);
  static const Duration fadeOutDuration = Duration(milliseconds: 250);
  static const Duration minSplashDuration = Duration(milliseconds: 1500);
}

class SplashScreen extends StatefulWidget {
  final Future<void> Function()? initializeApp;
  final ValueChanged<bool> onFinished;

  const SplashScreen({
    super.key,
    this.initializeApp,
    required this.onFinished,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _ringController;
  late final AnimationController _pulseController;
  late final AnimationController _fadeOutController;

  late final Animation<double> _enterScale;
  late final Animation<double> _enterOpacity;
  late final Animation<double> _pulseScale;
  late final Animation<double> _screenOpacity;

  bool _started = false;

  @override
  void initState() {
    super.initState();

    _enterController = AnimationController(
      vsync: this,
      duration: _SplashTokens.enterDuration,
    );
    _enterScale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(parent: _enterController, curve: Curves.easeOut),
    );
    _enterOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _enterController, curve: Curves.easeOut),
    );

    _ringController = AnimationController(
      vsync: this,
      duration: _SplashTokens.ringCycleDuration,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: _SplashTokens.pulseDuration,
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.06)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.06, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_pulseController);

    _fadeOutController = AnimationController(
      vsync: this,
      duration: _SplashTokens.fadeOutDuration,
    );
    _screenOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeOutController, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _enterController.value = 1.0;
    } else {
      _enterController.forward();
      _ringController.repeat();
    }

    _runReadinessSequence(reduceMotion: reduceMotion);
  }

  Future<void> _runReadinessSequence({required bool reduceMotion}) async {
    final minDelay = Future<void>.delayed(_SplashTokens.minSplashDuration);
    final appInit = widget.initializeApp != null
        ? widget.initializeApp!()
        : Future<void>.value();
    final seenFuture = OnboardingPage.hasSeen();

    final results = await Future.wait<dynamic>([minDelay, appInit, seenFuture]);
    if (!mounted) return;
    final hasSeenOnboarding = results[2] as bool;

    if (!reduceMotion) {
      await _pulseController.forward();
      if (!mounted) return;
      await _fadeOutController.forward();
      if (!mounted) return;
    }

    widget.onFinished(hasSeenOnboarding);
  }

  @override
  void dispose() {
    _enterController.dispose();
    _ringController.dispose();
    _pulseController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _SplashTokens.background,
        body: FadeTransition(
          opacity: _screenOpacity,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: _SplashTokens.haloSize,
                    height: _SplashTokens.haloSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 10% Turquoise Halo
                        Container(
                          width: _SplashTokens.haloSize,
                          height: _SplashTokens.haloSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _SplashTokens.turquoise.withValues(
                              alpha: 0.10,
                            ),
                          ),
                        ),
                        // Circular Progress Ring
                        AnimatedBuilder(
                          animation: _ringController,
                          builder: (context, _) {
                            final t = reduceMotion ? 0.0 : _ringController.value;
                            final breath = reduceMotion
                                ? 0.65
                                : 0.30 +
                                    0.50 * (0.5 - 0.5 * math.cos(t * 2 * math.pi));
                            final rotation =
                                reduceMotion ? 0.0 : t * 2 * math.pi;

                            return CustomPaint(
                              size: const Size(
                                _SplashTokens.ringSize,
                                _SplashTokens.ringSize,
                              ),
                              painter: _SplashRingPainter(
                                sweepFraction: breath,
                                rotationRadians: rotation,
                              ),
                            );
                          },
                        ),
                        // 140px Liquid-Glass Circle + Original Logo
                        FadeTransition(
                          opacity: _enterOpacity,
                          child: ScaleTransition(
                            scale: _enterScale,
                            child: ScaleTransition(
                              scale: _pulseScale,
                              child: ClipOval(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 20,
                                    sigmaY: 20,
                                  ),
                                  child: Container(
                                    width: _SplashTokens.glassCircleSize,
                                    height: _SplashTokens.glassCircleSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(
                                        alpha: 0.60,
                                      ),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _SplashTokens.darkTeal
                                              .withValues(alpha: 0.16),
                                          offset: const Offset(0, 18),
                                          blurRadius: 42,
                                          spreadRadius: -12,
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Image.asset(
                                      'assets/images/logo_icon_only.png',
                                      width: _SplashTokens.logoSize,
                                      height: _SplashTokens.logoSize,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'يدا بيد للإغاثة والتنمية',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _SplashTokens.darkTeal,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.36,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'معاً نصنع فرقاً في حياة المحتاجين',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _SplashTokens.mutedText,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'جارٍ التحميل',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _SplashTokens.mutedText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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

class _SplashRingPainter extends CustomPainter {
  final double sweepFraction;
  final double rotationRadians;

  const _SplashRingPainter({
    required this.sweepFraction,
    required this.rotationRadians,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - _SplashTokens.ringStroke) / 2;

    final trackPaint = Paint()
      ..color = _SplashTokens.ringTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = _SplashTokens.ringStroke;

    canvas.drawCircle(center, radius, trackPaint);

    final startAngle = -math.pi / 2 + rotationRadians;
    final sweepAngle = 2 * math.pi * sweepFraction;

    final arcPaint = Paint()
      ..color = _SplashTokens.turquoise
      ..style = PaintingStyle.stroke
      ..strokeWidth = _SplashTokens.ringStroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );

    // Leading end soft glow
    final endAngle = startAngle + sweepAngle;
    final tip = Offset(
      center.dx + radius * math.cos(endAngle),
      center.dy + radius * math.sin(endAngle),
    );

    final glowPaint = Paint()
      ..color = _SplashTokens.turquoise.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(tip, 5, glowPaint);

    final dotPaint = Paint()..color = _SplashTokens.turquoise;
    canvas.drawCircle(tip, 2.5, dotPaint);
  }

  @override
  bool shouldRepaint(_SplashRingPainter oldDelegate) {
    return oldDelegate.sweepFraction != sweepFraction ||
        oldDelegate.rotationRadians != rotationRadians;
  }
}
