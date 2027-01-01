import 'dart:ui' show FontFeature;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/network/api_exception.dart';
import 'package:hand_proj/core/theme/app_colors.dart';
import 'package:hand_proj/core/widgets/app_toast.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/sponsorship_providers.dart';

class SponsorshipRequestPage extends ConsumerStatefulWidget {
  const SponsorshipRequestPage({super.key});

  @override
  ConsumerState<SponsorshipRequestPage> createState() =>
      _SponsorshipRequestPageState();
}

class _SponsorshipRequestPageState
    extends ConsumerState<SponsorshipRequestPage> {
  static const int _minOrphans = 1;
  static const int _maxOrphans = 20;
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  int _orphansCount = _minOrphans;
  String? _contactError;
  Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(submitSponsorshipProvider.notifier).reset();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() => _fieldErrors.remove(key));
    }
  }

  void _onContactChanged(String key) {
    final shouldClearContact = _contactError != null;
    final shouldClearField = _fieldErrors.containsKey(key);
    if (!shouldClearContact && !shouldClearField) return;
    setState(() {
      if (shouldClearContact) _contactError = null;
      if (shouldClearField) _fieldErrors.remove(key);
    });
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/my-channel');
    }
  }

  bool _validate(AppLocalizations l10n) {
    final errors = <String, String>{};
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty) {
      errors['name'] = l10n.sponsorshipNameRequired;
    }
    if (email.isNotEmpty && !_emailRegex.hasMatch(email)) {
      errors['email'] = l10n.sponsorshipEmailInvalid;
    }

    final contactError = (phone.isEmpty && email.isEmpty)
        ? l10n.sponsorshipContactRequired
        : null;

    setState(() {
      _fieldErrors = errors;
      _contactError = contactError;
    });

    return errors.isEmpty && contactError == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final l10n = AppLocalizations.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final isAr = langCode == 'ar';

    if (!_validate(l10n)) return;

    final result = await ref.read(submitSponsorshipProvider.notifier).submit(
          name: _nameController.text,
          phone: _phoneController.text,
          email: _emailController.text,
          orphansCount: _orphansCount,
          message: _messageController.text,
        );

    if (!mounted) return;

    if (result != null) {
      ref.read(submitSponsorshipProvider.notifier).reset();
      context.go('/my-channel/request/confirmation', extra: result);
      return;
    }

    final submitState = ref.read(submitSponsorshipProvider);
    if (submitState case AsyncError(:final error)) {
      if (error is ApiException) {
        if (error.fieldErrors.isNotEmpty) {
          final mapped = <String, String>{};
          for (final entry in error.fieldErrors.entries) {
            if (entry.value.isNotEmpty) {
              mapped[entry.key] = entry.value.first;
            }
          }
          if (mapped.isNotEmpty) {
            setState(() => _fieldErrors = mapped);
            showAppToast(context, mapped.values.first, isError: true);
            return;
          }
        }
        showAppToast(context, error.messageFor(langCode), isError: true);
        return;
      }
    }

    showAppToast(
      context,
      isAr
          ? 'حدث خطأ غير متوقع، حاول مرة أخرى'
          : 'An unexpected error occurred. Please try again.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isLoading = ref.watch(submitSponsorshipProvider).isLoading;
    final bottomOffset = MediaQuery.paddingOf(context).bottom + 104;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: PageAppBar(
          showBack: true,
          onBack: _handleBack,
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(
                16,
                16,
                16,
                bottomOffset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.sponsorshipRequestPageTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.darkTeal,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        height: 34 / 26,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkTeal.withValues(alpha: 0.12),
                          blurRadius: 40,
                          spreadRadius: -12,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StitchInputField(
                            controller: _nameController,
                            label: l10n.sponsorshipNameLabel,
                            hint: l10n.sponsorshipNameHint,
                            icon: Icons.person_outline_rounded,
                            enabled: !isLoading,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            errorText: _fieldErrors['name'],
                            onChanged: (_) => _clearFieldError('name'),
                          ),
                          const SizedBox(height: 12),
                          _StitchInputField(
                            controller: _phoneController,
                            label: l10n.sponsorshipPhoneLabel,
                            hint: l10n.sponsorshipPhoneHint,
                            icon: Icons.phone_outlined,
                            enabled: !isLoading,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            forceLtr: true,
                            errorText: _fieldErrors['phone'],
                            highlightError: _contactError != null,
                            onChanged: (_) => _onContactChanged('phone'),
                          ),
                          const SizedBox(height: 12),
                          _StitchInputField(
                            controller: _emailController,
                            label: l10n.sponsorshipEmailLabel,
                            hint: l10n.sponsorshipEmailHint,
                            icon: Icons.mail_outline_rounded,
                            enabled: !isLoading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            forceLtr: true,
                            errorText: _fieldErrors['email'],
                            highlightError: _contactError != null,
                            onChanged: (_) => _onContactChanged('email'),
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              _contactError ?? l10n.sponsorshipContactHelper,
                              style: TextStyle(
                                color: _contactError != null
                                    ? colors.error
                                    : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                height: 16 / 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _StitchOrphansRow(
                            label: l10n.sponsorshipOrphansLabel,
                            value: _orphansCount,
                            min: _minOrphans,
                            max: _maxOrphans,
                            enabled: !isLoading,
                            errorText: _fieldErrors['orphans_count'],
                            onChanged: (next) {
                              setState(() {
                                _orphansCount = next;
                                _fieldErrors.remove('orphans_count');
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          _StitchInputField(
                            controller: _messageController,
                            label: l10n.sponsorshipMessageLabel,
                            hint: l10n.sponsorshipMessageHint,
                            icon: Icons.edit_note_rounded,
                            enabled: !isLoading,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            minLines: 3,
                            maxLines: 5,
                            errorText: _fieldErrors['message'],
                            onChanged: (_) => _clearFieldError('message'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _PinnedSubmitBar(
                label: l10n.sponsorshipSubmitButton,
                isLoading: isLoading,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StitchInputField extends StatefulWidget {
  const _StitchInputField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.enabled,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.forceLtr = false,
    this.minLines = 1,
    this.maxLines = 1,
    this.errorText,
    this.highlightError = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool forceLtr;
  final int minLines;
  final int maxLines;
  final String? errorText;
  final bool highlightError;
  final ValueChanged<String>? onChanged;

  @override
  State<_StitchInputField> createState() => _StitchInputFieldState();
}

class _StitchInputFieldState extends State<_StitchInputField> {
  final _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus != _hasFocus) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isMultiline = widget.maxLines > 1;
    final isError = widget.errorText != null || widget.highlightError;

    final borderColor = isError
        ? errorColor
        : (_hasFocus ? AppColors.turquoise : AppColors.border);

    final accentColor = isError
        ? errorColor
        : (_hasFocus ? AppColors.darkTeal : AppColors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: widget.enabled ? _focusNode.requestFocus : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: const Cubic(0.2, 0.8, 0.2, 1),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: borderColor,
                width: (_hasFocus || isError) ? 1.2 : 1,
              ),
              boxShadow: _hasFocus
                  ? [
                      BoxShadow(
                        color: (isError ? errorColor : AppColors.turquoise)
                            .withValues(alpha: 0.16),
                        blurRadius: 0,
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              crossAxisAlignment: isMultiline
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: isMultiline ? 10 : 0),
                  child: Icon(widget.icon, size: 20, color: accentColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      TextField(
                        controller: widget.controller,
                        focusNode: _focusNode,
                        enabled: widget.enabled,
                        keyboardType: widget.keyboardType,
                        textInputAction: widget.textInputAction,
                        textCapitalization: widget.textCapitalization,
                        autofillHints: widget.autofillHints,
                        textDirection:
                            widget.forceLtr ? TextDirection.ltr : null,
                        textAlign: widget.forceLtr && isRtl
                            ? TextAlign.right
                            : TextAlign.start,
                        minLines: widget.minLines,
                        maxLines: widget.maxLines,
                        onChanged: widget.onChanged,
                        style: const TextStyle(
                          color: AppColors.darkTeal,
                          fontSize: 15,
                          height: 23 / 15,
                        ),
                        decoration: InputDecoration(
                          hintText: widget.hint,
                          hintStyle: TextStyle(
                            color:
                                AppColors.textSecondary.withValues(alpha: 0.60),
                            fontSize: 15,
                          ),
                          isDense: true,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Text(
              widget.errorText!,
              style: TextStyle(
                color: errorColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StitchOrphansRow extends StatelessWidget {
  const _StitchOrphansRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.enabled,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final bool enabled;
  final ValueChanged<int> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final canDecrement = enabled && value > min;
    final canIncrement = enabled && value < max;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: errorText != null ? errorColor : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.diversity_1_outlined,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.darkTeal,
                    fontSize: 15,
                    height: 23 / 15,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _MiniCircleButton(
                icon: Icons.remove_rounded,
                enabled: canDecrement,
                onTap: () => onChanged(value - 1),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 20),
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.darkTeal,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _MiniCircleButton(
                icon: Icons.add_rounded,
                enabled: canIncrement,
                onTap: () => onChanged(value + 1),
              ),
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Text(
              errorText!,
              style: TextStyle(
                color: errorColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniCircleButton extends StatelessWidget {
  const _MiniCircleButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 18,
            color: enabled
                ? AppColors.darkTeal
                : AppColors.textSecondary.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}

class _PinnedSubmitBar extends StatelessWidget {
  const _PinnedSubmitBar({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          stops: const [0.0, 0.7, 1.0],
          colors: [
            AppColors.background,
            AppColors.background.withValues(alpha: 0.92),
            AppColors.background.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.darkTeal.withValues(alpha: isLoading ? 0.65 : 0.90),
                  AppColors.darkTeal.withValues(alpha: isLoading ? 0.75 : 1.0),
                ],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkTeal.withValues(alpha: 0.34),
                  blurRadius: 28,
                  spreadRadius: -6,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: isLoading ? null : onPressed,
                customBorder: const StadiumBorder(),
                child: SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: Center(
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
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
