import 'package:cached_network_image/cached_network_image.dart';
import 'package:hand_proj/core/utils/app_image_cache_manager.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// عارض معاينة الصورة بالحجم الكبير في منتصف الشاشة مع دعم التكبير بإصبعين والسحب.
/// يُستخدم مع `showGeneralDialog` (انتقال Fade + Scale) ولا يعتمد على `Hero`.
class AppImageViewer {
  AppImageViewer._();

  static Future<void> show(
    BuildContext context, {
    required String imageUrl,
    String? semanticLabel,
  }) {
    final l10n = AppLocalizations.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return showGeneralDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierLabel: l10n.imageClose,
      barrierColor: Colors.black.withValues(alpha: 0.82),
      transitionDuration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return _AppImageViewerDialog(
          imageUrl: imageUrl,
          semanticLabel: semanticLabel,
        );
      },
      transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
        if (disableAnimations) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _AppImageViewerDialog extends StatelessWidget {
  const _AppImageViewerDialog({
    required this.imageUrl,
    this.semanticLabel,
  });

  final String imageUrl;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // رفع سقف الدقة للضعف (بحد أقصى 2400px) للحفاظ على الوضوح عند التكبير
    final cacheWidth = screenWidth.isFinite && screenWidth > 0
        ? (screenWidth * dpr * 2).round().clamp(1080, 2400)
        : null;

    Widget image = CachedNetworkImage(
      imageUrl: imageUrl,
      cacheManager: AppImageCacheManager.instance,
      fit: BoxFit.contain,
      memCacheWidth: cacheWidth,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      placeholder: (context, url) => const SizedBox(
        width: 32,
        height: 32,
        child: CircularProgressIndicator.adaptive(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          strokeWidth: 2.5,
        ),
      ),
      errorWidget: (context, url, error) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.broken_image_outlined,
          color: Colors.white70,
          size: 40,
        ),
      ),
    );

    if (semanticLabel != null) {
      image = Semantics(
        image: true,
        label: semanticLabel,
        child: image,
      );
    }

    return SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // مساحة التكبير بإصبعين والسحب تشمل كامل الشاشة دون قصّ
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              clipBehavior: Clip.none,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // إغلاق المعاينة عند الضغط في أي مكان خارج الصورة
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox.expand(),
                  ),

                  // الصورة في المنتصف بأبعادها الأصلية دون قص ومع هوامش مناسبة
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 64,
                      ),
                      child: GestureDetector(
                        // امتصاص النقرة فوق الصورة نفسها حتى لا تُغلق عند لمسها
                        excludeFromSemantics: true,
                        onTap: () {},
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: image,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // زر الإغلاق ثابت فوق الصورة بمساحة لمس لا تقل عن 48x48dp
          Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(top: 12, end: 12),
              child: Material(
                type: MaterialType.transparency,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: l10n.imageClose,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.45),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
