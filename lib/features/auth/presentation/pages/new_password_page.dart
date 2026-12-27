import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/header_parts.dart';
import '../providers/auth_provider.dart';

class NewPasswordPage extends ConsumerStatefulWidget {
  final String resetToken;

  const NewPasswordPage({super.key, this.resetToken = ''});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);
  static const Color _surface = Color(0xFFF7FAFA);
  static const Color _muted = Color(0xFF59797B);

  @override
  ConsumerState<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends ConsumerState<NewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _newPwController = TextEditingController();
  final _confirmPwController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  int _strengthScore = 0;

  @override
  void initState() {
    super.initState();
    _newPwController.addListener(_updateStrength);
  }

  void _updateStrength() {
    final len = _newPwController.text.length;
    final score = len == 0
        ? 0
        : len < 5
        ? 1
        : len < 8
        ? 2
        : len < 11
        ? 3
        : 4;
    if (score != _strengthScore) {
      setState(() => _strengthScore = score);
    }
  }

  @override
  void dispose() {
    _newPwController.dispose();
    _confirmPwController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final isLoading = ref.watch(authProvider).isLoading;
    final hasMinLength = _newPwController.text.length >= 8;
    final hasNumberOrSymbol = RegExp(
      r'[0-9!@#$%^&*(),.?":{}|<>]',
    ).hasMatch(_newPwController.text);

    return Scaffold(
      backgroundColor: NewPasswordPage._surface,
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
                                color: NewPasswordPage._darkTeal.withValues(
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
                            color: NewPasswordPage._darkTeal,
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
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: Column(
                      children: [
                        // Centered 88px Soft Icon Bubble (Shield-Check)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: NewPasswordPage._turquoise.withValues(
                              alpha: 0.03,
                            ),
                            border: Border.all(
                              color: NewPasswordPage._turquoise.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: NewPasswordPage._turquoise.withValues(
                                alpha: 0.06,
                              ),
                              border: Border.all(
                                color: NewPasswordPage._turquoise.withValues(
                                  alpha: 0.20,
                                ),
                              ),
                            ),
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: NewPasswordPage._turquoise.withValues(
                                  alpha: 0.15,
                                ),
                                border: Border.all(color: Colors.white),
                                boxShadow: [
                                  BoxShadow(
                                    color: NewPasswordPage._turquoise
                                        .withValues(alpha: 0.22),
                                    offset: const Offset(0, 14),
                                    blurRadius: 34,
                                    spreadRadius: -8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.verified_user_outlined,
                                color: NewPasswordPage._darkTeal,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isAr ? 'كلمة مرور جديدة' : 'New Password',
                          style: const TextStyle(
                            color: NewPasswordPage._darkTeal,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAr
                              ? 'اختر كلمة مرور قوية لحسابك'
                              : 'Choose a strong password for your account',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: NewPasswordPage._muted,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Elevated White Card (32px radius)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: NewPasswordPage._darkTeal.withValues(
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _pwField(
                                  controller: _newPwController,
                                  label: isAr
                                      ? 'كلمة المرور الجديدة'
                                      : 'New Password',
                                  obscure: _obscureNew,
                                  onToggle: () => setState(
                                    () => _obscureNew = !_obscureNew,
                                  ),
                                  validator: (v) {
                                    if (v == null || v.length < 8) {
                                      return isAr
                                          ? '8 أحرف على الأقل'
                                          : 'At least 8 characters';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: List.generate(4, (i) {
                                    final active = i < _strengthScore;
                                    final color = !active
                                        ? const Color(0xFFE3EEEE)
                                        : (i >= 2
                                              ? NewPasswordPage._turquoise
                                              : NewPasswordPage._darkTeal);
                                    return Expanded(
                                      child: Container(
                                        height: 5,
                                        margin: EdgeInsetsDirectional.only(
                                          end: i < 3 ? 6 : 0,
                                        ),
                                        decoration: BoxDecoration(
                                          color: color,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 12),
                                _ReqCheck(
                                  met: hasMinLength,
                                  text: isAr
                                      ? '8 أحرف على الأقل'
                                      : 'At least 8 characters',
                                ),
                                const SizedBox(height: 4),
                                _ReqCheck(
                                  met: hasNumberOrSymbol,
                                  text: isAr
                                      ? 'تتضمن أرقاماً أو رموزاً'
                                      : 'Includes numbers or symbols',
                                ),
                                const SizedBox(height: 14),
                                _pwField(
                                  controller: _confirmPwController,
                                  label: isAr
                                      ? 'تأكيد كلمة المرور'
                                      : 'Confirm Password',
                                  obscure: _obscureConfirm,
                                  onToggle: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                  validator: (v) {
                                    if (v != _newPwController.text) {
                                      return isAr
                                          ? 'كلمتا المرور غير متطابقتين'
                                          : 'Passwords do not match';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              if (!(_formKey.currentState?.validate() ??
                                  false)) {
                                return;
                              }
                              final ok = await ref
                                  .read(authProvider.notifier)
                                  .resetPassword(
                                    resetToken: widget.resetToken,
                                    password: _newPwController.text,
                                    passwordConfirmation:
                                        _confirmPwController.text,
                                  );
                              if (!context.mounted) return;
                              if (ok) {
                                showAppToast(
                                  context,
                                  isAr
                                      ? 'تم تغيير كلمة المرور بنجاح'
                                      : 'Password updated successfully',
                                );
                                context.go('/auth/login');
                              } else {
                                final msg =
                                    ref.read(authProvider).errorMessage ??
                                    (isAr
                                        ? 'تعذّر تغيير كلمة المرور'
                                        : 'Failed to update password');
                                showAppToast(context, msg, isError: true);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NewPasswordPage._darkTeal,
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shadowColor: NewPasswordPage._darkTeal.withValues(
                          alpha: 0.34,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        isAr ? 'حفظ' : 'Save',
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

  Widget _pwField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      style: const TextStyle(color: NewPasswordPage._darkTeal, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: NewPasswordPage._muted,
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          color: NewPasswordPage._muted,
          size: 20,
        ),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: NewPasswordPage._muted,
            size: 20,
          ),
        ),
        filled: true,
        fillColor: NewPasswordPage._surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFE3EEEE)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFE3EEEE)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(
            color: NewPasswordPage._turquoise,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _ReqCheck extends StatelessWidget {
  final bool met;
  final String text;

  const _ReqCheck({required this.met, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.check_circle,
          size: 16,
          color: met ? NewPasswordPage._turquoise : const Color(0xFFD5E5E5),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: NewPasswordPage._darkTeal,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
