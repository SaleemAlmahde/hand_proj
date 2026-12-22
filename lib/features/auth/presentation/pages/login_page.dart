import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/header_parts.dart';
import '../providers/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);
  static const Color _surface = Color(0xFFF7FAFA);
  static const Color _muted = Color(0xFF59797B);

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _contactController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: LoginPage._surface,
      body: Stack(
        children: [
          // Faint oversized logo watermark in top corner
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
                // Header: Circular Glass Back Button + HeaderLanguagePill
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _GlassBackButton(onTap: () => context.pop()),
                      const HeaderLanguagePill(),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(
                      children: [
                        // 96px White Glass Circle Logo with Soft Turquoise Halo
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.90),
                            border: Border.all(
                              color: LoginPage._turquoise.withValues(
                                alpha: 0.18,
                              ),
                              width: 4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: LoginPage._turquoise.withValues(
                                  alpha: 0.22,
                                ),
                                offset: const Offset(0, 14),
                                blurRadius: 34,
                                spreadRadius: -8,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(14),
                          child: Image.asset(
                            'assets/images/logo_icon_only.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isAr ? 'أهلاً بك' : 'Welcome Back',
                          style: const TextStyle(
                            color: LoginPage._darkTeal,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAr
                              ? 'سجّل دخولك لتحفظ تبرعاتك وقنواتك'
                              : 'Sign in to save your donations and channels',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: LoginPage._muted,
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
                                color: LoginPage._darkTeal.withValues(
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
                                _AuthInputField(
                                  controller: _contactController,
                                  label: isAr
                                      ? 'الهاتف أو البريد'
                                      : 'Phone or Email',
                                  hint: 'name@example.org',
                                  icon: Icons.mail_outline_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) {
                                    final val = v?.trim() ?? '';
                                    if (val.isEmpty) {
                                      return isAr
                                          ? 'أدخل البريد الإلكتروني أو رقم الهاتف'
                                          : 'Enter email or phone number';
                                    }
                                    final isEmail = RegExp(
                                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                    ).hasMatch(val);
                                    final isPhone = RegExp(
                                      r'^(\+|00)[1-9]\d{6,14}$',
                                    ).hasMatch(
                                      val.replaceAll(RegExp(r'[\s\-\(\)]'), ''),
                                    );
                                    if (!isEmail && !isPhone) {
                                      return isAr
                                          ? 'أدخل بريد إلكتروني صحيح أو رقم هاتف دولي (مثال: +963...)'
                                          : 'Enter a valid email or international phone (+963...)';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                _AuthInputField(
                                  controller: _passwordController,
                                  label: isAr ? 'كلمة المرور' : 'Password',
                                  hint: '••••••••',
                                  icon: Icons.lock_outline_rounded,
                                  obscureText: _obscurePassword,
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      );
                                    },
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: LoginPage._muted,
                                      size: 20,
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return isAr
                                          ? 'أدخل كلمة المرور'
                                          : 'Enter password';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: TextButton(
                                    onPressed: () =>
                                        context.push('/auth/forgot-password'),
                                    child: Text(
                                      isAr
                                          ? 'نسيت كلمة المرور؟'
                                          : 'Forgot password?',
                                      style: const TextStyle(
                                        color: LoginPage._darkTeal,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        // Glass Info Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white),
                            boxShadow: [
                              BoxShadow(
                                color: LoginPage._darkTeal.withValues(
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
                              const Icon(
                                Icons.favorite,
                                color: LoginPage._turquoise,
                                size: 17,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  isAr
                                      ? 'الحساب اختياري، يمكنك التبرع وطلب الكفالة بدونه.'
                                      : 'Account is optional, you can donate and sponsor without one.',
                                  style: const TextStyle(
                                    color: LoginPage._darkTeal,
                                    fontSize: 12,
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
                // Bottom Pinned Action
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isAr ? 'ليس لديك حساب؟' : "Don't have an account?",
                            style: const TextStyle(
                              color: LoginPage._muted,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.pushReplacement('/auth/register'),
                            child: Text(
                              isAr ? 'إنشاء حساب' : 'Create Account',
                              style: const TextStyle(
                                color: LoginPage._darkTeal,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: authState.isLoading
                              ? null
                              : () async {
                                  if (!(_formKey.currentState?.validate() ??
                                      false)) {
                                    return;
                                  }
                                  final ok = await ref
                                      .read(authProvider.notifier)
                                      .login(
                                        login: _contactController.text,
                                        password: _passwordController.text,
                                      );
                                  if (!context.mounted) return;
                                  if (ok) {
                                    final name =
                                        ref.read(authProvider).user?.name ?? '';
                                    showAppToast(
                                      context,
                                      isAr
                                          ? 'أهلاً بك $name'
                                          : 'Welcome back $name',
                                    );
                                    context.pop();
                                  } else {
                                    final msg =
                                        ref.read(authProvider).errorMessage ??
                                        (isAr
                                            ? 'فشل تسجيل الدخول'
                                            : 'Sign in failed');
                                    showAppToast(context, msg, isError: true);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: LoginPage._darkTeal,
                            foregroundColor: Colors.white,
                            elevation: 6,
                            shadowColor: LoginPage._darkTeal.withValues(
                              alpha: 0.34,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: const StadiumBorder(),
                          ),
                          child: authState.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isAr ? 'دخول' : 'Sign In',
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

class _GlassBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _GlassBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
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
              color: LoginPage._darkTeal.withValues(alpha: 0.12),
              offset: const Offset(0, 6),
              blurRadius: 16,
              spreadRadius: -4,
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: LoginPage._darkTeal,
          size: 18,
        ),
      ),
    );
  }
}

class _AuthInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _AuthInputField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
        color: LoginPage._darkTeal,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: LoginPage._muted, fontSize: 13),
        hintStyle: TextStyle(
          color: LoginPage._muted.withValues(alpha: 0.55),
          fontSize: 14,
        ),
        prefixIcon: Icon(icon, color: LoginPage._muted, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: LoginPage._surface,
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
          borderSide: const BorderSide(color: LoginPage._turquoise, width: 1.5),
        ),
      ),
    );
  }
}
