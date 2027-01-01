import 'dart:ui' show FontFeature;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/network/api_exception.dart';
import 'package:hand_proj/core/theme/app_colors.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/sponsorship_request_entity.dart';
import '../providers/sponsorship_providers.dart';

class TrackSponsorshipPage extends ConsumerStatefulWidget {
  const TrackSponsorshipPage({
    super.key,
    this.initialCode,
  });

  final String? initialCode;

  @override
  ConsumerState<TrackSponsorshipPage> createState() =>
      _TrackSponsorshipPageState();
}

class _TrackSponsorshipPageState extends ConsumerState<TrackSponsorshipPage> {
  late final TextEditingController _codeController;
  final FocusNode _codeFocusNode = FocusNode();
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCode?.trim() ?? '';
    _codeController = TextEditingController(text: initial);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(trackSponsorshipProvider.notifier);
      notifier.reset();
      if (initial.isNotEmpty) {
        notifier.track(initial);
      }
    });
  }

  @override
  void didUpdateWidget(covariant TrackSponsorshipPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextCode = widget.initialCode?.trim();
    final prevCode = oldWidget.initialCode?.trim();
    if (nextCode != null && nextCode.isNotEmpty && nextCode != prevCode) {
      _codeController.text = nextCode;
      if (_validationError != null) {
        setState(() => _validationError = null);
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(trackSponsorshipProvider.notifier).track(nextCode);
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _codeFocusNode.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/my-channel');
    }
  }

  void _submit() {
    if (ref.read(trackSponsorshipProvider).isLoading) return;

    final l10n = AppLocalizations.of(context);
    final code = _codeController.text.trim();

    if (code.isEmpty) {
      setState(() => _validationError = l10n.sponsorshipTrackCodeRequired);
      _codeFocusNode.requestFocus();
      return;
    }

    if (_validationError != null) {
      setState(() => _validationError = null);
    }

    FocusScope.of(context).unfocus();
    ref.read(trackSponsorshipProvider.notifier).track(code);
  }

  _StatusCardData _statusDataFor(
    SponsorshipRequest request,
    AppLocalizations l10n,
    ColorScheme colors,
    bool isAr,
  ) {
    return switch (request.status) {
      SponsorshipRequestStatus.underReview => _StatusCardData(
          keyValue: 'status-under-review-${request.requestNo}',
          icon: Icons.schedule_rounded,
          circleBackground: const Color(0xFFEBF5F5),
          circleBorder: AppColors.border.withValues(alpha: 0.60),
          circleForeground: AppColors.darkTeal,
          badgeBackground: AppColors.darkTeal,
          badgeForeground: Colors.white,
          badgeLabel: l10n.sponsorshipStatusUnderReview,
          description: isAr
              ? 'الطلب لدى المنظمة'
              : 'The request is with the organization',
        ),
      SponsorshipRequestStatus.approved => _StatusCardData(
          keyValue: 'status-approved-${request.requestNo}',
          icon: Icons.check_circle_outline_rounded,
          circleBackground: const Color(0xFFE0F7F6),
          circleBorder: AppColors.turquoise.withValues(alpha: 0.30),
          circleForeground: AppColors.darkTeal,
          badgeBackground: AppColors.turquoise,
          badgeForeground: const Color(0xFF00201E),
          badgeLabel: l10n.sponsorshipStatusApproved,
          description: isAr
              ? 'تمت الموافقة على طلبك، ستتواصل معك المنظمة قريباً'
              : 'Your request has been approved. The organization will contact you soon.',
        ),
      SponsorshipRequestStatus.rejected => _StatusCardData(
          keyValue: 'status-rejected-${request.requestNo}',
          icon: Icons.cancel_outlined,
          circleBackground: colors.error.withValues(alpha: 0.10),
          circleBorder: colors.error.withValues(alpha: 0.22),
          circleForeground: colors.error,
          badgeBackground: colors.error,
          badgeForeground: colors.onError,
          badgeLabel: l10n.sponsorshipStatusRejected,
          description: isAr
              ? 'تعذّر قبول الطلب حالياً'
              : 'The request could not be approved at this time.',
        ),
      SponsorshipRequestStatus.unknown => _StatusCardData(
          keyValue: 'status-unknown-${request.requestNo}',
          icon: Icons.help_outline_rounded,
          circleBackground: AppColors.background,
          circleBorder: AppColors.border,
          circleForeground: AppColors.textSecondary,
          badgeBackground: AppColors.textSecondary,
          badgeForeground: Colors.white,
          badgeLabel: isAr ? 'غير معروفة' : 'Unknown',
          description: isAr
              ? 'يرجى التواصل مع المنظمة لمزيد من التفاصيل'
              : 'Please contact the organization for more details.',
        ),
    };
  }

  _StatusCardData _errorDataFor(
    Object error,
    ColorScheme colors,
    String langCode,
  ) {
    final isAr = langCode == 'ar';

    if (error is ApiException) {
      if (error.code == 'REQUEST_NOT_FOUND' || error.statusCode == 404) {
        return _StatusCardData(
          keyValue: 'error-not-found',
          icon: Icons.search_off_rounded,
          circleBackground: AppColors.background,
          circleBorder: AppColors.border,
          circleForeground: AppColors.textSecondary,
          badgeBackground: AppColors.textSecondary,
          badgeForeground: Colors.white,
          badgeLabel: isAr ? 'غير موجود' : 'Not Found',
          description: error.messageFor(langCode),
        );
      }

      if (error.statusCode == 429 ||
          error.code == 'TOO_MANY_REQUESTS' ||
          error.code == 'TOO_MANY_ATTEMPTS') {
        final message = error.code == 'TOO_MANY_ATTEMPTS'
            ? error.messageFor(langCode)
            : (isAr
                ? 'تجاوزت الحد المسموح من المحاولات، يرجى الانتظار دقيقة ثم المحاولة مجدداً'
                : 'Too many requests. Please wait a minute and try again.');
        return _StatusCardData(
          keyValue: 'error-rate-limit',
          icon: Icons.hourglass_top_rounded,
          circleBackground: const Color(0xFFFFF4E5),
          circleBorder: const Color(0xFFFFE0B2),
          circleForeground: const Color(0xFF9A5B00),
          badgeBackground: const Color(0xFF9A5B00),
          badgeForeground: Colors.white,
          badgeLabel: isAr ? 'حاول لاحقاً' : 'Try Again Later',
          description: message,
        );
      }

      return _StatusCardData(
        keyValue: 'error-api-${error.code}',
        icon: Icons.error_outline_rounded,
        circleBackground: colors.error.withValues(alpha: 0.10),
        circleBorder: colors.error.withValues(alpha: 0.22),
        circleForeground: colors.error,
        badgeBackground: colors.error,
        badgeForeground: colors.onError,
        badgeLabel: isAr ? 'تعذّر التحقق' : 'Unable to Check',
        description: error.firstValidationError ?? error.messageFor(langCode),
      );
    }

    return _StatusCardData(
      keyValue: 'error-generic',
      icon: Icons.error_outline_rounded,
      circleBackground: colors.error.withValues(alpha: 0.10),
      circleBorder: colors.error.withValues(alpha: 0.22),
      circleForeground: colors.error,
      badgeBackground: colors.error,
      badgeForeground: colors.onError,
      badgeLabel: isAr ? 'تعذّر التحقق' : 'Unable to Check',
      description: isAr
          ? 'حدث خطأ غير متوقع، يرجى المحاولة مجدداً'
          : 'An unexpected error occurred. Please try again.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final isAr = langCode == 'ar';
    final trackState = ref.watch(trackSponsorshipProvider);
    final isLoading = trackState.isLoading;

    final Widget resultSection = trackState.when(
      loading: () => _LoadingStatusCard(
        key: const ValueKey('status-loading'),
        label: isAr ? 'جارٍ التحقق...' : 'Checking...',
        subtitle: isAr
            ? 'يرجى الانتظار لحظة'
            : 'Please wait a moment',
      ),
      error: (error, _) {
        final data = _errorDataFor(error, colors, langCode);
        return _StatusCard(key: ValueKey(data.keyValue), data: data);
      },
      data: (request) {
        if (request == null) {
          return Padding(
            key: const ValueKey('status-empty'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              l10n.sponsorshipTrackEmptyHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 22 / 14,
              ),
            ),
          );
        }
        final data = _statusDataFor(request, l10n, colors, isAr);
        return _StatusCard(key: ValueKey(data.keyValue), data: data);
      },
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: PageAppBar(
          showBack: true,
          onBack: _handleBack,
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              16,
              16,
              16,
              MediaQuery.paddingOf(context).bottom + 32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.sponsorshipTrackPageTitle,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.darkTeal,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      height: 34 / 26,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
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
                        _TrackCodeField(
                          controller: _codeController,
                          focusNode: _codeFocusNode,
                          label: l10n.sponsorshipRequestNoLabel,
                          hint: l10n.sponsorshipTrackInputHint,
                          enabled: !isLoading,
                          errorText: _validationError,
                          onChanged: (_) {
                            if (_validationError != null) {
                              setState(() => _validationError = null);
                            }
                          },
                          onSubmitted: _submit,
                        ),
                        const SizedBox(height: 16),
                        _GradientTrackButton(
                          label: l10n.sponsorshipTrackButton,
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: AlignmentDirectional.topCenter,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  child: resultSection,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrackCodeField extends StatelessWidget {
  const _TrackCodeField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hint,
    required this.enabled,
    required this.errorText,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final String hint;
  final bool enabled;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListenableBuilder(
          listenable: focusNode,
          builder: (context, child) {
            final isFocused = focusNode.hasFocus;
            final borderColor = hasError
                ? errorColor
                : isFocused
                    ? AppColors.turquoise
                    : AppColors.border;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: const Cubic(0.2, 0.8, 0.2, 1),
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor),
                boxShadow: isFocused && !hasError
                    ? [
                        BoxShadow(
                          color: AppColors.turquoise.withValues(alpha: 0.16),
                          spreadRadius: 3,
                        ),
                      ]
                    : const [],
              ),
              child: child,
            );
          },
          child: Row(
            children: [
              const Icon(
                Icons.tag_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 16 / 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        enabled: enabled,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.search,
                        textAlign: TextAlign.start,
                        onChanged: onChanged,
                        onSubmitted: (_) => onSubmitted(),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          height: 22 / 15,
                          color: AppColors.darkTeal,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                        decoration: InputDecoration(
                          hintText: hint,
                          hintStyle: TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.65,
                            ),
                          ),
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Text(
              errorText!,
              style: TextStyle(
                color: errorColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 16 / 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _GradientTrackButton extends StatelessWidget {
  const _GradientTrackButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: isLoading ? 0.80 : 1.0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.darkTeal.withValues(alpha: 0.90),
              AppColors.darkTeal,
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
              height: 48,
              width: double.infinity,
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 20 / 14,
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

class _StatusCardData {
  const _StatusCardData({
    required this.keyValue,
    required this.icon,
    required this.circleBackground,
    required this.circleBorder,
    required this.circleForeground,
    required this.badgeBackground,
    required this.badgeForeground,
    required this.badgeLabel,
    required this.description,
  });

  final String keyValue;
  final IconData icon;
  final Color circleBackground;
  final Color circleBorder;
  final Color circleForeground;
  final Color badgeBackground;
  final Color badgeForeground;
  final String badgeLabel;
  final String description;
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    super.key,
    required this.data,
  });

  final _StatusCardData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkTeal.withValues(alpha: 0.10),
              blurRadius: 36,
              spreadRadius: -10,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: data.circleBackground,
                  border: Border.all(color: data.circleBorder),
                ),
                alignment: Alignment.center,
                child: Icon(
                  data.icon,
                  size: 26,
                  color: data.circleForeground,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: data.badgeBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: Text(
                          data.badgeLabel,
                          style: TextStyle(
                            color: data.badgeForeground,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            height: 16 / 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.description,
                      style: const TextStyle(
                        color: AppColors.darkTeal,
                        fontSize: 15,
                        height: 23 / 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingStatusCard extends StatelessWidget {
  const _LoadingStatusCard({
    super.key,
    required this.label,
    required this.subtitle,
  });

  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkTeal.withValues(alpha: 0.10),
              blurRadius: 36,
              spreadRadius: -10,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEBF5F5),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.60),
                  ),
                ),
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.darkTeal,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.darkTeal,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 22 / 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 20 / 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
