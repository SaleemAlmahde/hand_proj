import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/header_parts.dart';
import '../providers/auth_provider.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);
  static const Color _surface = Color(0xFFF7FAFA);
  static const Color _muted = Color(0xFF59797B);

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();

  @override
  void dispose() {
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final isLoading = ref.watch(authProvider).isLoading;

    return Scaffold(
      backgroundColor: ForgotPasswordPage._surface,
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
                                color: ForgotPasswordPage._darkTeal.withValues(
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
                            color: ForgotPasswordPage._darkTeal,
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
                        // Centered 88px Soft Icon Bubble with Concentric Rings
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ForgotPasswordPage._turquoise.withValues(
                              alpha: 0.03,
                            ),
                            border: Border.all(
                              color: ForgotPasswordPage._turquoise.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ForgotPasswordPage._turquoise.withValues(
                                alpha: 0.06,
                              ),
                              border: Border.all(
                                color: ForgotPasswordPage._turquoise.withValues(
                                  alpha: 0.20,
                                ),
                              ),
                            ),
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: ForgotPasswordPage._turquoise.withValues(
                                  alpha: 0.15,
                                ),
                                border: Border.all(color: Colors.white),
                                boxShadow: [
                                  BoxShadow(
                                    color: ForgotPasswordPage._turquoise
                                        .withValues(alpha: 0.22),
                                    offset: const Offset(0, 14),
                                    blurRadius: 34,
                                    spreadRadius: -8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.lock_reset_rounded,
                                color: ForgotPasswordPage._darkTeal,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          isAr ? 'استعادة الدخول' : 'Password Recovery',
                          style: const TextStyle(
                            color: ForgotPasswordPage._darkTeal,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isAr
                              ? 'أدخل الهاتف أو البريد المسجّل في الحساب.'
                              : 'Enter the phone number or email registered to your account.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: ForgotPasswordPage._muted,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 28),
                        // Elevated White Card (32px radius)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: ForgotPasswordPage._darkTeal.withValues(
                                  alpha: 0.12,
                                ),
                                offset: const Offset(0, 18),
                                blurRadius: 40,
                                spreadRadius: -12,
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: TextFormField(
                              controller: _contactController,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return isAr
                                      ? 'أدخل الهاتف أو البريد'
                                      : 'Enter phone or email';
                                }
                                return null;
                              },
                              style: const TextStyle(
                                color: ForgotPasswordPage._darkTeal,
                                fontSize: 15,
                              ),
                              decoration: InputDecoration(
                                labelText: isAr
                                    ? 'الهاتف أو البريد'
                                    : 'Phone or Email',
                                hintText: 'name@example.org',
                                labelStyle: const TextStyle(
                                  color: ForgotPasswordPage._darkTeal,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                hintStyle: TextStyle(
                                  color: ForgotPasswordPage._muted.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                                prefixIcon: const Icon(
                                  Icons.mail_outline_rounded,
                                  color: ForgotPasswordPage._darkTeal,
                                  size: 20,
                                ),
                                filled: true,
                                fillColor: ForgotPasswordPage._surface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: const BorderSide(
                                    color: ForgotPasswordPage._turquoise,
                                    width: 2,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: const BorderSide(
                                    color: ForgotPasswordPage._turquoise,
                                    width: 2,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: const BorderSide(
                                    color: ForgotPasswordPage._turquoise,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Bottom-Pinned Note + Primary Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isAr
                            ? 'سيصلك رمز على الوسيلة نفسها.'
                            : 'You will receive a verification code via the same method.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: ForgotPasswordPage._muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  if (!(_formKey.currentState?.validate() ??
                                      false)) {
                                    return;
                                  }
                                  final login = _contactController.text.trim();
                                  final ok = await ref
                                      .read(authProvider.notifier)
                                      .forgotPassword(login: login);
                                  if (!context.mounted) return;
                                  if (ok) {
                                    showAppToast(
                                      context,
                                      isAr
                                          ? 'تم إرسال رمز التحقق (راجع سجل الخادم مؤقتاً)'
                                          : 'Verification code sent (check server log for now)',
                                    );
                                    context.push(
                                      '/auth/verify-otp',
                                      extra: login,
                                    );
                                  } else {
                                    final msg =
                                        ref.read(authProvider).errorMessage ??
                                        (isAr
                                            ? 'تعذّر إرسال الرمز'
                                            : 'Failed to send code');
                                    showAppToast(context, msg, isError: true);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ForgotPasswordPage._darkTeal,
                            foregroundColor: Colors.white,
                            elevation: 6,
                            shadowColor: ForgotPasswordPage._darkTeal
                                .withValues(alpha: 0.34),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: const StadiumBorder(),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isAr ? 'إرسال الرمز' : 'Send Code',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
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
        ],
      ),
    );
  }
}
