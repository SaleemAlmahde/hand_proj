import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/header_parts.dart';
import '../providers/auth_provider.dart';

class OtpVerificationPage extends ConsumerStatefulWidget {
  final String login;

  const OtpVerificationPage({super.key, this.login = ''});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);
  static const Color _surface = Color(0xFFF7FAFA);
  static const Color _muted = Color(0xFF59797B);

  @override
  ConsumerState<OtpVerificationPage> createState() =>
      _OtpVerificationPageState();
}

class _OtpVerificationPageState extends ConsumerState<OtpVerificationPage> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _timer;
  int _secondsLeft = 45;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _formattedTime {
    final s = _secondsLeft.toString().padLeft(2, '0');
    return '00:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final isLoading = ref.watch(authProvider).isLoading;

    return Scaffold(
      backgroundColor: OtpVerificationPage._surface,
      body: Stack(
        children: [
          Positioned(
            top: -40,
            left: -40,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.04,
                child: Image.asset(
                  'assets/images/logo_icon_only.png',
                  width: 260,
                  height: 260,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => context.pop(),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.78),
                            border: Border.all(color: Colors.white),
                            boxShadow: [
                              BoxShadow(
                                color: OtpVerificationPage._darkTeal.withValues(
                                  alpha: 0.12,
                                ),
                                offset: const Offset(0, 6),
                                blurRadius: 16,
                                spreadRadius: -4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: OtpVerificationPage._darkTeal,
                            size: 18,
                          ),
                        ),
                      ),
                      const HeaderLanguagePill(),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(
                      children: [
                        // Centered 88px Soft Icon Bubble
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: OtpVerificationPage._turquoise.withValues(
                              alpha: 0.03,
                            ),
                            border: Border.all(
                              color: OtpVerificationPage._turquoise.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: OtpVerificationPage._turquoise.withValues(
                                alpha: 0.06,
                              ),
                              border: Border.all(
                                color: OtpVerificationPage._turquoise
                                    .withValues(alpha: 0.20),
                              ),
                            ),
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: OtpVerificationPage._turquoise
                                    .withValues(alpha: 0.15),
                                border: Border.all(color: Colors.white),
                                boxShadow: [
                                  BoxShadow(
                                    color: OtpVerificationPage._turquoise
                                        .withValues(alpha: 0.22),
                                    offset: const Offset(0, 14),
                                    blurRadius: 34,
                                    spreadRadius: -8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.mark_chat_read_outlined,
                                color: OtpVerificationPage._darkTeal,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          isAr ? 'أدخل الرمز' : 'Enter Verification Code',
                          style: const TextStyle(
                            color: OtpVerificationPage._darkTeal,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isAr
                              ? 'أرسلنا رمزاً إلى الوسيلة التي أدخلتها'
                              : 'We sent a code to the contact method you entered',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: OtpVerificationPage._muted,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 28),
                        // 6 Equal OTP Boxes (LTR)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            children: List.generate(6, (index) {
                              return Expanded(
                                child: Container(
                                  height: 56,
                                  margin: EdgeInsets.symmetric(
                                    horizontal: index == 0 || index == 5
                                        ? 2
                                        : 4,
                                  ),
                                  child: TextField(
                                    controller: _controllers[index],
                                    focusNode: _focusNodes[index],
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    maxLength: 1,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: const TextStyle(
                                      color: OtpVerificationPage._darkTeal,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    decoration: InputDecoration(
                                      counterText: '',
                                      filled: true,
                                      fillColor: Colors.white,
                                      contentPadding: EdgeInsets.zero,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: const BorderSide(
                                          color: Colors.white,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFE3EEEE),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: const BorderSide(
                                          color: OtpVerificationPage._turquoise,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    onChanged: (val) {
                                      if (val.isNotEmpty && index < 5) {
                                        _focusNodes[index + 1].requestFocus();
                                      } else if (val.isEmpty && index > 0) {
                                        _focusNodes[index - 1].requestFocus();
                                      }
                                    },
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Glass Pill with Countdown + Resend
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white),
                            boxShadow: [
                              BoxShadow(
                                color: OtpVerificationPage._darkTeal.withValues(
                                  alpha: 0.08,
                                ),
                                offset: const Offset(0, 8),
                                blurRadius: 22,
                                spreadRadius: -6,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formattedTime,
                                style: const TextStyle(
                                  color: OtpVerificationPage._muted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 1,
                                height: 16,
                                color: const Color(0xFFE3EEEE),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: (_secondsLeft == 0 && !isLoading)
                                    ? () async {
                                        _startTimer();
                                        if (widget.login.isNotEmpty) {
                                          final ok = await ref
                                              .read(authProvider.notifier)
                                              .forgotPassword(
                                                login: widget.login,
                                              );
                                          if (!context.mounted) return;
                                          if (ok) {
                                            showAppToast(
                                              context,
                                              isAr
                                                  ? 'تم إعادة إرسال الرمز'
                                                  : 'Code resent',
                                            );
                                          }
                                        }
                                      }
                                    : null,
                                child: Text(
                                  isAr ? 'إعادة الإرسال' : 'Resend',
                                  style: TextStyle(
                                    color: _secondsLeft == 0
                                        ? OtpVerificationPage._darkTeal
                                        : OtpVerificationPage._muted.withValues(
                                            alpha: 0.5,
                                          ),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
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
                // Bottom-Pinned Primary Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              final code = _controllers
                                  .map((c) => c.text)
                                  .join();
                              if (code.length < 6) {
                                showAppToast(
                                  context,
                                  isAr
                                      ? 'أدخل الرمز المكون من 6 أرقام'
                                      : 'Enter the 6-digit code',
                                  isError: true,
                                );
                                return;
                              }
                              final resetToken = await ref
                                  .read(authProvider.notifier)
                                  .verifyOtp(login: widget.login, otp: code);
                              if (!context.mounted) return;
                              if (resetToken != null) {
                                context.push(
                                  '/auth/new-password',
                                  extra: resetToken,
                                );
                              } else {
                                final msg =
                                    ref.read(authProvider).errorMessage ??
                                    (isAr
                                        ? 'رمز التحقق غير صحيح أو منتهي الصلاحية'
                                        : 'The reset code is invalid or has expired.');
                                showAppToast(context, msg, isError: true);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: OtpVerificationPage._darkTeal,
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shadowColor: OtpVerificationPage._darkTeal.withValues(
                          alpha: 0.34,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        isAr ? 'تأكيد' : 'Verify',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
