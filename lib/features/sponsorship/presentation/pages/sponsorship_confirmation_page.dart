import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/theme/app_colors.dart';
import 'package:hand_proj/core/widgets/app_toast.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/sponsorship_request_entity.dart';

class SponsorshipConfirmationPage extends StatefulWidget {
  const SponsorshipConfirmationPage({
    super.key,
    required this.request,
  });

  final SponsorshipRequest request;

  @override
  State<SponsorshipConfirmationPage> createState() =>
      _SponsorshipConfirmationPageState();
}

class _SponsorshipConfirmationPageState
    extends State<SponsorshipConfirmationPage> {
  Timer? _copyResetTimer;
  bool _copied = false;

  @override
  void dispose() {
    _copyResetTimer?.cancel();
    super.dispose();
  }

  void _goToChannel() {
    context.go('/my-channel');
  }

  void _goToTrack() {
    final uri = Uri(
      path: '/my-channel/track',
      queryParameters: {'code': widget.request.requestNo},
    );
    context.go(uri.toString());
  }

  Future<void> _copyRequestNo() async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: widget.request.requestNo));
    if (!mounted) return;

    _copyResetTimer?.cancel();
    setState(() => _copied = true);
    showAppToast(context, l10n.sponsorshipCopiedMessage);

    _copyResetTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  String _statusLabel(
    SponsorshipRequestStatus status,
    AppLocalizations l10n,
    bool isAr,
  ) {
    return switch (status) {
      SponsorshipRequestStatus.underReview => l10n.sponsorshipStatusUnderReview,
      SponsorshipRequestStatus.approved => l10n.sponsorshipStatusApproved,
      SponsorshipRequestStatus.rejected => l10n.sponsorshipStatusRejected,
      SponsorshipRequestStatus.unknown => isAr ? 'غير معروفة' : 'Unknown',
    };
  }

  (Color background, Color foreground) _statusColors(
    SponsorshipRequestStatus status,
    ColorScheme colors,
  ) {
    return switch (status) {
      SponsorshipRequestStatus.underReview => (
          AppColors.darkTeal,
          Colors.white,
        ),
      SponsorshipRequestStatus.approved => (
          AppColors.turquoise,
          const Color(0xFF00201E),
        ),
      SponsorshipRequestStatus.rejected => (
          colors.error,
          colors.onError,
        ),
      SponsorshipRequestStatus.unknown => (
          AppColors.textSecondary,
          Colors.white,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bottomOffset = MediaQuery.paddingOf(context).bottom + 104;
    final (badgeBg, badgeFg) = _statusColors(widget.request.status, colors);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goToChannel();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: PageAppBar(
          showBack: true,
          onBack: _goToChannel,
        ),
        body: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    16,
                    24,
                    16,
                    bottomOffset,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          (constraints.maxHeight - 24 - bottomOffset).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const _SuccessHaloBadge(),
                            const SizedBox(height: 16),
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.sponsorshipConfirmTitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: AppColors.darkTeal,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  height: 34 / 26,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.sponsorshipConfirmSubtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.darkTeal,
                                fontSize: 15,
                                height: 23 / 15,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.white),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.darkTeal.withValues(alpha: 0.12),
                                blurRadius: 40,
                                spreadRadius: -12,
                                offset: const Offset(0, 18),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.sponsorshipRequestNoLabel,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        height: 20 / 14,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Directionality(
                                              textDirection: TextDirection.ltr,
                                              child: Text(
                                                widget.request.requestNo,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontFamily: 'monospace',
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  height: 22 / 15,
                                                  fontFeatures: [
                                                    FontFeature
                                                        .tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          _CopyIconButton(
                                            copied: _copied,
                                            tooltip:
                                                l10n.sponsorshipCopyTooltip,
                                            onTap: _copyRequestNo,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(
                                  height: 24,
                                  thickness: 1,
                                  color:
                                      AppColors.border.withValues(alpha: 0.60),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.sponsorshipStatusLabel,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        height: 20 / 14,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: badgeBg,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        child: Text(
                                          _statusLabel(
                                            widget.request.status,
                                            l10n,
                                            isAr,
                                          ),
                                          style: TextStyle(
                                            color: badgeFg,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            height: 16 / 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _PinnedActionBar(
                label: l10n.sponsorshipTrackNowButton,
                onPressed: _goToTrack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessHaloBadge extends StatelessWidget {
  const _SuccessHaloBadge();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.turquoise.withValues(alpha: 0.04),
          border: Border.all(
            color: AppColors.turquoise.withValues(alpha: 0.15),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.turquoise.withValues(alpha: 0.08),
            border: Border.all(
              color: AppColors.turquoise.withValues(alpha: 0.25),
            ),
          ),
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.turquoise,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.50),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.turquoise.withValues(alpha: 0.45),
                  blurRadius: 34,
                  spreadRadius: -8,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check_rounded,
              size: 46,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _CopyIconButton extends StatelessWidget {
  const _CopyIconButton({
    required this.copied,
    required this.tooltip,
    required this.onTap,
  });

  final bool copied;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.background,
        shape: CircleBorder(
          side: BorderSide(
            color: AppColors.border.withValues(alpha: 0.80),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: AppColors.turquoise.withValues(alpha: 0.10),
          splashColor: AppColors.turquoise.withValues(alpha: 0.16),
          child: SizedBox(
            width: 32,
            height: 32,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                copied ? Icons.check_rounded : Icons.content_copy_rounded,
                key: ValueKey(copied),
                size: 16,
                color: AppColors.darkTeal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinnedActionBar extends StatelessWidget {
  const _PinnedActionBar({
    required this.label,
    required this.onPressed,
  });

  final String label;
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
          padding: const EdgeInsets.all(16),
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
                onTap: onPressed,
                customBorder: const StadiumBorder(),
                child: SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: Center(
                    child: Text(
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
