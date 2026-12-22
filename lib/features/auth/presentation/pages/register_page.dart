import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/header_parts.dart';
import '../providers/auth_provider.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);
  static const Color _surface = Color(0xFFF7FAFA);
  static const Color _muted = Color(0xFF59797B);

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  int _strengthScore = 0;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updateStrength);
  }

  void _updateStrength() {
    final len = _passwordController.text.length;
    final score = len == 0
        ? 0
        : len < 4
        ? 1
        : len < 8
        ? 2
        : len < 10
        ? 3
        : 4;
    if (score != _strengthScore) {
      setState(() => _strengthScore = score);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: RegisterPage._surface,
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
            // Sticky Header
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
                            color: RegisterPage._darkTeal.withValues(
                              alpha: 0.12,
                            ),
                            offset: const Offset(0, 4),
                            blurRadius: 14,
                            spreadRadius: -4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: RegisterPage._darkTeal,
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  children: [
                    // 80px White Glass Circle Logo with Soft Turquoise Halo
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: RegisterPage._turquoise.withValues(alpha: 0.06),
                        border: Border.all(
                          color: RegisterPage._turquoise.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Container(
                        width: 80,
                        height: 80,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.88),
                          border: Border.all(color: Colors.white),
                          boxShadow: [
                            BoxShadow(
                              color: RegisterPage._turquoise.withValues(
                                alpha: 0.22,
                              ),
                              offset: const Offset(0, 12),
                              blurRadius: 28,
                              spreadRadius: -8,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/logo_icon_only.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isAr ? 'إنشاء حساب' : 'Create Account',
                      style: const TextStyle(
                        color: RegisterPage._darkTeal,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isAr
                          ? 'احفظ تبرعاتك وقنواتك في مكان واحد'
                          : 'Save your donations and channels in one place',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: RegisterPage._darkTeal,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Elevated White Card (32px radius)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: RegisterPage._darkTeal.withValues(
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
                            _buildField(
                              controller: _nameController,
                              label: isAr ? 'الاسم الكامل' : 'Full Name',
                              hint: isAr ? 'سارة الأحمد' : 'Sara Al-Ahmad',
                              icon: Icons.person_outline_rounded,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return isAr ? 'أدخل الاسم' : 'Enter name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _contactController,
                              label: isAr
                                  ? 'الهاتف أو البريد'
                                  : 'Phone or Email',
                              hint: 'sara@example.com',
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
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _passwordController,
                              label: isAr ? 'كلمة المرور' : 'Password',
                              hint: '••••••••',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: RegisterPage._muted,
                                  size: 20,
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.length < 8) {
                                  return isAr
                                      ? '8 محارف على الأقل'
                                      : 'At least 8 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            // 4-Segment Strength Bar
                            Row(
                              children: List.generate(4, (i) {
                                final active = i < _strengthScore;
                                final color = !active
                                    ? const Color(0xFFE3EEEE)
                                    : (i >= 2
                                          ? RegisterPage._turquoise
                                          : RegisterPage._darkTeal);
                                return Expanded(
                                  child: Container(
                                    height: 4,
                                    margin: EdgeInsetsDirectional.only(
                                      end: i < 3 ? 6 : 0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _confirmController,
                              label: isAr
                                  ? 'تأكيد كلمة المرور'
                                  : 'Confirm Password',
                              hint: '••••••••',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscureConfirm,
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: RegisterPage._muted,
                                  size: 20,
                                ),
                              ),
                              validator: (v) {
                                if (v != _passwordController.text) {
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
                            color: RegisterPage._darkTeal.withValues(
                              alpha: 0.08,
                            ),
                            offset: const Offset(0, 8),
                            blurRadius: 20,
                            spreadRadius: -6,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.favorite,
                            color: RegisterPage._turquoise,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              isAr
                                  ? 'الحساب اختياري، يمكنك التبرع وطلب الكفالة بدونه.'
                                  : 'Account is optional; you can donate and request sponsorship without it.',
                              style: const TextStyle(
                                color: RegisterPage._darkTeal,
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
            // Bottom Pinned Area
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isAr ? 'لديك حساب؟' : 'Already have an account?',
                        style: const TextStyle(
                          color: RegisterPage._muted,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.pushReplacement('/auth/login'),
                        child: Text(
                          isAr ? 'تسجيل الدخول' : 'Sign In',
                          style: const TextStyle(
                            color: RegisterPage._darkTeal,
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
                                  .register(
                                    name: _nameController.text,
                                    contact: _contactController.text,
                                    password: _passwordController.text,
                                    passwordConfirmation:
                                        _confirmController.text,
                                  );
                              if (!context.mounted) return;
                              if (ok) {
                                final name =
                                    ref.read(authProvider).user?.name ?? '';
                                showAppToast(
                                  context,
                                  isAr
                                      ? 'تم إنشاء حسابك، أهلاً بك $name'
                                      : 'Account created! Welcome $name',
                                );
                                context.pop();
                              } else {
                                final msg =
                                    ref.read(authProvider).errorMessage ??
                                    (isAr
                                        ? 'فشل إنشاء الحساب'
                                        : 'Registration failed');
                                showAppToast(context, msg, isError: true);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: RegisterPage._darkTeal,
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shadowColor: RegisterPage._darkTeal.withValues(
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
                              isAr ? 'إنشاء حساب' : 'Create Account',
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

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: RegisterPage._darkTeal, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: RegisterPage._muted, fontSize: 13),
        hintStyle: TextStyle(
          color: RegisterPage._muted.withValues(alpha: 0.55),
          fontSize: 14,
        ),
        prefixIcon: Icon(icon, color: RegisterPage._muted, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: RegisterPage._surface,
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
            color: RegisterPage._turquoise,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
