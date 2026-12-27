import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:hand_proj/core/utils/app_image_cache_manager.dart';
import 'package:hand_proj/core/widgets/app_image_viewer.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// يحدد الأيقونة المناسبة عند عدم وجود رابط للصورة.
enum ImageKind { generic, project, story, orphan }

/// ويدجت موحّدة لعرض صور الشبكة مع الكاش، Shimmer، Fade-in،
/// حالات الفشل، إعادة المحاولة، والمعاينة الاختيارية.
class AppNetworkImage extends StatefulWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.enablePreview = false,
    this.retryable = false,
    this.kind = ImageKind.generic,
    this.memCacheWidth,
    this.heroTag,
    this.semanticLabel,
  }) : assert(
         aspectRatio == null || width == null || height == null,
         'لا يمكن تمرير aspectRatio مع width وheight معاً',
       );

  final String? imageUrl;
  final double? width;
  final double? height;
  final double? aspectRatio;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final bool enablePreview;
  final bool retryable;
  final ImageKind kind;
  final int? memCacheWidth;
  final String? heroTag;
  final String? semanticLabel;

  @override
  State<AppNetworkImage> createState() => _AppNetworkImageState();
}

class _AppNetworkImageState extends State<AppNetworkImage> {
  int _retryCount = 0;
  bool _isRetrying = false;

  @override
  void didUpdateWidget(covariant AppNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _retryCount = 0;
      _isRetrying = false;
    }
  }

  Future<void> _handleRetry(String url) async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);

    await CachedNetworkImage.evictFromCache(
      url,
      cacheManager: AppImageCacheManager.instance,
    );

    if (!mounted) return;
    setState(() {
      _retryCount++;
      _isRetrying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget child = _buildContent(context);

    if (widget.borderRadius != null) {
      child = ClipRRect(borderRadius: widget.borderRadius!, child: child);
    }

    if (widget.aspectRatio != null) {
      child = AspectRatio(aspectRatio: widget.aspectRatio!, child: child);
    }

    if (widget.width != null || widget.height != null) {
      child = SizedBox(
        width: widget.width,
        height: widget.height,
        child: child,
      );
    }

    if (widget.heroTag != null) {
      child = Hero(
        tag: widget.heroTag!,
        flightShuttleBuilder: (
          flightContext,
          animation,
          flightDirection,
          fromHeroContext,
          toHeroContext,
        ) {
          final targetHero = flightDirection == HeroFlightDirection.push
              ? fromHeroContext.widget as Hero
              : toHeroContext.widget as Hero;
          return targetHero.child;
        },
        child: child,
      );
    }

    return child;
  }

  Widget _buildContent(BuildContext context) {
    final url = widget.imageUrl?.trim();
    if (url == null || url.isEmpty) {
      return _EmptyPlaceholder(kind: widget.kind);
    }

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final colors = Theme.of(context).colorScheme;
    final placeholderColor = Color.lerp(
      colors.surfaceContainerHighest,
      colors.primary,
      0.05,
    )!;

    // للصور ذات Hero (أو memCacheWidth يدوي): نتجاوز LayoutBuilder
    // ونوحّد الدقة على عرض الشاشة حتى لا يتغيّر مفتاح الكاش أثناء الطيران.
    if (widget.memCacheWidth != null || widget.heroTag != null) {
      final screenWidth = MediaQuery.sizeOf(context).width;
      final cacheWidth =
          widget.memCacheWidth ??
          (screenWidth.isFinite && screenWidth > 0
              ? (screenWidth * dpr).round()
              : null);

      return _buildCachedImage(
        url: url,
        cacheWidth: cacheWidth,
        cacheHeight: null,
        disableAnimations: disableAnimations,
        placeholderColor: placeholderColor,
        highlightColor: colors.surface,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int? resolvedCacheWidth;
        int? resolvedCacheHeight;

        final logicalWidth = constraints.maxWidth;
        final logicalHeight = constraints.maxHeight;

        if (logicalWidth.isFinite && logicalWidth > 0) {
          resolvedCacheWidth = _bucketPixels(logicalWidth * dpr);
        } else if (logicalHeight.isFinite && logicalHeight > 0) {
          resolvedCacheHeight = _bucketPixels(logicalHeight * dpr);
        }

        return _buildCachedImage(
          url: url,
          cacheWidth: resolvedCacheWidth,
          cacheHeight: resolvedCacheHeight,
          disableAnimations: disableAnimations,
          placeholderColor: placeholderColor,
          highlightColor: colors.surface,
        );
      },
    );
  }

  Widget _buildCachedImage({
    required String url,
    required int? cacheWidth,
    required int? cacheHeight,
    required bool disableAnimations,
    required Color placeholderColor,
    required Color highlightColor,
  }) {
    return CachedNetworkImage(
      key: ValueKey('$url#$_retryCount'),
      imageUrl: url,
      cacheManager: AppImageCacheManager.instance,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      alignment: widget.alignment,
      memCacheWidth: cacheWidth,
      memCacheHeight: cacheHeight,
      fadeInDuration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 260),
      fadeOutDuration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 160),
      // يُضاف GestureDetector فقط عند تفعيل المعاينة وبعد نجاح التحميل
      imageBuilder: widget.enablePreview
          ? (context, imageProvider) => GestureDetector(
              onTap: () => AppImageViewer.show(
                context,
                imageUrl: url,
                semanticLabel: widget.semanticLabel,
              ),
              child: Image(
                image: imageProvider,
                width: widget.width,
                height: widget.height,
                fit: widget.fit,
                alignment: widget.alignment,
                gaplessPlayback: true,
              ),
            )
          : null,
      placeholder: (context, imageUrl) => disableAnimations
          ? ColoredBox(color: placeholderColor)
          : _ShimmerBox(
              baseColor: placeholderColor,
              highlightColor: highlightColor,
            ),
      errorWidget: (context, imageUrl, error) => _ErrorFallback(
        backgroundColor: placeholderColor,
        retryable: widget.retryable,
        isRetrying: _isRetrying,
        onRetry: () => _handleRetry(url),
      ),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox({required this.baseColor, required this.highlightColor});

  final Color baseColor;
  final Color highlightColor;

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final slide = (_controller.value * 3.0) - 2.0;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(slide, -0.3),
              end: Alignment(slide + 1.0, 0.3),
              colors: [
                widget.baseColor,
                widget.highlightColor,
                widget.baseColor,
              ],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
          child: const SizedBox.shrink(),
        );
      },
    );
  }
}

class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder({required this.kind});

  final ImageKind kind;

  IconData get _icon => switch (kind) {
    ImageKind.generic => Icons.image_outlined,
    ImageKind.project => Icons.volunteer_activism_outlined,
    ImageKind.story => Icons.auto_stories_outlined,
    ImageKind.orphan => Icons.person_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = Color.lerp(
      colors.surfaceContainerHighest,
      colors.primary,
      0.05,
    )!;

    return ColoredBox(
      color: background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shortest = _finiteShortestSide(constraints, fallback: 64);
          final iconSize = (shortest * 0.42).clamp(18.0, 48.0);
          return Center(
            child: Icon(
              _icon,
              size: iconSize,
              color: colors.primary.withValues(alpha: 0.45),
            ),
          );
        },
      ),
    );
  }
}

class _ErrorFallback extends StatelessWidget {
  const _ErrorFallback({
    required this.backgroundColor,
    required this.retryable,
    required this.isRetrying,
    required this.onRetry,
  });

  final Color backgroundColor;
  final bool retryable;
  final bool isRetrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return ColoredBox(
      color: backgroundColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxHeight = constraints.maxHeight;
          final shortest = _finiteShortestSide(constraints, fallback: 96);
          final showFullRetry =
              retryable && (!maxHeight.isFinite || maxHeight >= 110);
          final showCompactRetry = retryable && !showFullRetry;
          final logoSize = (shortest * (showFullRetry ? 0.34 : 0.48)).clamp(
            20.0,
            64.0,
          );

          if (showCompactRetry) {
            return Center(
              child: IconButton(
                onPressed: isRetrying ? null : onRetry,
                tooltip: l10n.imageRetry,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                color: colors.primary,
                icon: const Icon(Icons.refresh_rounded),
              ),
            );
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: 0.28,
                    child: Image.asset(
                      'assets/images/logo_icon_only.png',
                      width: logoSize,
                      height: logoSize,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.broken_image_outlined,
                        size: logoSize * 0.75,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (showFullRetry) ...[
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TextButton.icon(
                        onPressed: isRetrying ? null : onRetry,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: colors.primary,
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(l10n.imageRetry),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

double _finiteShortestSide(BoxConstraints constraints, {double fallback = 64}) {
  final w = constraints.maxWidth;
  final h = constraints.maxHeight;
  if (w.isFinite && h.isFinite) return math.min(w, h);
  if (w.isFinite) return w;
  if (h.isFinite) return h;
  return fallback;
}

int _bucketPixels(double pixels) {
  return ((pixels / 256).ceil() * 256).clamp(128, 2048);
}
