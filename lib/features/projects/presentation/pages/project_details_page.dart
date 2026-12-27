import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/app_network_image.dart';
import 'package:hand_proj/core/widgets/header_parts.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';
import 'package:hand_proj/features/projects/presentation/providers/projects_providers.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/refresh/app_refresh_indicator.dart';

class ProjectDetailsPage extends ConsumerWidget {
  const ProjectDetailsPage({
    super.key,
    required this.projectId,
    this.heroTag,
    this.initialImageUrl,
  });

  final int projectId;
  final String? heroTag;
  final String? initialImageUrl;

  static const double _heroHeight = 310;
  static const double _sheetOverlap = 28;

  String _statusLabel(ProjectStatus status, AppLocalizations l10n) {
    return switch (status) {
      ProjectStatus.ongoing => l10n.statusOngoing,
      ProjectStatus.completed => l10n.statusCompleted,
      ProjectStatus.seasonal => l10n.statusSeasonal,
    };
  }

  (Color, Color) _statusColors(ProjectStatus status, ColorScheme colors) {
    return switch (status) {
      ProjectStatus.ongoing => (colors.primary, colors.onPrimary),
      ProjectStatus.completed => (colors.secondary, colors.onPrimary),
      ProjectStatus.seasonal => (colors.tertiary, colors.onTertiary),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailsProvider(projectId));
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final trimmedInitial = initialImageUrl?.trim();
    final hasInitialHero =
        heroTag != null && trimmedInitial != null && trimmedInitial.isNotEmpty;

    final currentProject = projectAsync.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      data: (value) => value,
      loading: () => null,
      error: (_, _) => null,
    );

    final allImages = currentProject != null
        ? {
            if (currentProject.coverImageUrl?.trim().isNotEmpty ?? false)
              currentProject.coverImageUrl!.trim(),
            for (final image in currentProject.images)
              if (image.url?.trim().isNotEmpty ?? false) image.url!.trim(),
          }.toList()
        : <String>[
            if (trimmedInitial != null && trimmedInitial.isNotEmpty)
              trimmedInitial,
          ];

    Widget buildError() => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 42, color: colors.error),
            const SizedBox(height: 12),
            Text(
              l10n.projectLoadError,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                ref.invalidate(projectDetailsProvider(projectId));
              },
              child: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: colors.surface,
      body: Stack(
        children: [
          Column(
            children: [
              if (currentProject == null && !hasInitialHero)
                Expanded(
                  child: projectAsync.when(
                    skipLoadingOnReload: true,
                    skipLoadingOnRefresh: true,
                    loading: () => Center(
                      child: CircularProgressIndicator(color: colors.primary),
                    ),
                    error: (_, _) => buildError(),
                    data: (_) => const SizedBox.shrink(),
                  ),
                )
              else
                Expanded(
                  child: AppRefreshIndicator(
                    child: SingleChildScrollView(
                      physics: currentProject != null
                          ? const AlwaysScrollableScrollPhysics()
                          : const NeverScrollableScrollPhysics(),
                      child: Stack(
                        children: [
                          // معرض الصور العلوي ثابت في مكانه لا يُهدم عند وصول البيانات
                          SizedBox(
                            height: _heroHeight,
                            width: double.infinity,
                            child: _ProjectImagesCarousel(
                              imageUrls: allImages,
                              bottomOverlayInset: _sheetOverlap,
                              heroTag: heroTag,
                              // قيمة غير null دائماً حتى لا يتبدّل غلاف Semantics داخل AppNetworkImage
                              semanticLabel: currentProject?.title?.trim() ?? '',
                            ),
                          ),

                          // ورقة التفاصيل البيضاء المتداخلة مع أسفل الصورة
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(
                              top: _heroHeight - _sheetOverlap,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(28),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                            child: projectAsync.when(
                              skipLoadingOnReload: true,
                              skipLoadingOnRefresh: true,
                              loading: () => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 56,
                                ),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                              error: (_, _) => buildError(),
                              data: (project) {
                                final locations = project.locations
                                    .where(
                                      (location) =>
                                          location.name != null &&
                                          location.name!.trim().isNotEmpty,
                                    )
                                    .toList();

                                final (badgeBg, badgeFg) = _statusColors(
                                  project.status,
                                  colors,
                                );

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // العنوان + شارة الحالة
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child:
                                              (project.title != null &&
                                                  project.title!
                                                      .trim()
                                                      .isNotEmpty)
                                              ? Semantics(
                                                  header: true,
                                                  child: Text(
                                                    project.title!.trim(),
                                                    style: theme
                                                        .textTheme
                                                        .headlineSmall
                                                        ?.copyWith(
                                                          color: colors.primary,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          height: 1.35,
                                                        ),
                                                  ),
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                        const SizedBox(width: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 5,
                                          ),
                                          decoration: ShapeDecoration(
                                            color: badgeBg,
                                            shape: const StadiumBorder(),
                                          ),
                                          child: Text(
                                            _statusLabel(project.status, l10n),
                                            maxLines: 1,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: badgeFg,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    // الوصف
                                    if (project.description != null &&
                                        project.description!
                                            .trim()
                                            .isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        project.description!.trim(),
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                              height: 1.7,
                                            ),
                                      ),
                                    ],

                                    // مواقع المشروع
                                    if (locations.isNotEmpty) ...[
                                      const SizedBox(height: 20),
                                      Divider(
                                        height: 1,
                                        color: colors.outlineVariant.withValues(
                                          alpha: 0.6,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        l10n.projectLocations,
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(color: colors.primary),
                                      ),
                                      const SizedBox(height: 12),
                                      for (
                                        var i = 0;
                                        i < locations.length;
                                        i++
                                      ) ...[
                                        if (i > 0) const SizedBox(height: 10),
                                        _LocationCard(
                                          name: locations[i].name!.trim(),
                                          onTap: () {
                                            context.push(
                                              '/home/map?locationId=${locations[i].id}&projectId=$projectId',
                                            );
                                          },
                                        ),
                                      ],
                                    ],
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // زر التبرع السفلي
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () {
                        // TODO: ربط صفحة التبرع بالمشروع الحالي.
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: const StadiumBorder(),
                        textStyle: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(l10n.donateToProject),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // شريط الرجوع والمشاركة الموحّد فوق الصورة
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: OverlayAppBar(
              trailing: HeaderCircleButton(
                icon: Icons.share_outlined,
                onPressed: () {
                  // TODO: إضافة مشاركة رابط المشروع لاحقاً.
                },
                tooltip: '',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// معرض الصور العلوي مع النقاط التفاعلية
// ═══════════════════════════════════════════════
class _ProjectImagesCarousel extends StatefulWidget {
  const _ProjectImagesCarousel({
    required this.imageUrls,
    required this.bottomOverlayInset,
    this.heroTag,
    this.semanticLabel,
  });

  final List<String> imageUrls;
  final double bottomOverlayInset;
  final String? heroTag;
  final String? semanticLabel;

  @override
  State<_ProjectImagesCarousel> createState() => _ProjectImagesCarouselState();
}

class _ProjectImagesCarouselState extends State<_ProjectImagesCarousel> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(covariant _ProjectImagesCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= widget.imageUrls.length &&
        widget.imageUrls.isNotEmpty) {
      _currentIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.isEmpty) {
      return AppNetworkImage(
        imageUrl: null,
        kind: ImageKind.project,
        heroTag: widget.heroTag,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: widget.imageUrls.length,
          onPageChanged: (index) {
            setState(() => _currentIndex = index);
          },
          itemBuilder: (context, index) {
            return AppNetworkImage(
              imageUrl: widget.imageUrls[index],
              kind: ImageKind.project,
              enablePreview: true,
              retryable: true,
              heroTag: index == 0 ? widget.heroTag : null,
              semanticLabel: widget.semanticLabel,
            );
          },
        ),

        // نقاط التنقل تظهر فقط عند وجود أكثر من صورة
        if (widget.imageUrls.length > 1)
          Positioned(
            left: 16,
            right: 16,
            bottom: widget.bottomOverlayInset + 12,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: ShapeDecoration(
                  color: Colors.black.withValues(alpha: 0.30),
                  shape: const StadiumBorder(),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < widget.imageUrls.length; i++)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _goToPage(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            width: _currentIndex == i ? 20 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentIndex == i
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.50),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════
// بطاقة موقع المشروع
// ═══════════════════════════════════════════════
class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
