import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';
import 'package:hand_proj/features/projects/presentation/providers/projects_providers.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/refresh/app_refresh_indicator.dart';

// TODO: انقل الألوان إلى AppColors.
const _primary = Color(0xFF0E7C86);
const _titleColor = Color(0xFF1F2D3D);
const _bodyColor = Color(0xFF4A5663);
const _mutedColor = Color(0xFF8A94A0);
const _dividerColor = Color(0xFFE6EAEE);
const _placeholderColor = Color(0xFFDDE4E8);

class ProjectDetailsPage extends ConsumerWidget {
  const ProjectDetailsPage({super.key, required this.projectId});

  final int projectId;

  String _statusLabel(ProjectStatus status, AppLocalizations l10n) {
    switch (status) {
      case ProjectStatus.ongoing:
        return l10n.statusOngoing;
      case ProjectStatus.completed:
        return l10n.statusCompleted;
      case ProjectStatus.seasonal:
        return l10n.statusSeasonal;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailsProvider(projectId));
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageAppBar(title: l10n.projectDetails),

            Expanded(
              child: projectAsync.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: true,
                loading: () => const Center(
                  child: CircularProgressIndicator(color: _primary),
                ),

                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 40,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.projectLoadError,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _bodyColor, fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            ref.invalidate(projectDetailsProvider(projectId));
                          },
                          child: Text(l10n.tryAgain),
                        ),
                      ],
                    ),
                  ),
                ),

                data: (project) {
                  final locations = project.locations
                      .where(
                        (location) =>
                            location.name != null &&
                            location.name!.trim().isNotEmpty,
                      )
                      .toList();

                  final images = project.images
                      .where(
                        (image) =>
                            image.url != null && image.url!.trim().isNotEmpty,
                      )
                      .toList();

                  return AppRefreshIndicator(
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        // صورة الغلاف
                        AspectRatio(
                          aspectRatio: 16 / 10,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: _buildNetworkImage(
                              project.coverImageUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // العنوان والحالة
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (project.title != null &&
                                project.title!.trim().isNotEmpty)
                              Semantics(
                                header: true,
                                child: Text(
                                  project.title!,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    height: 1.3,
                                    color: _titleColor,
                                  ),
                                ),
                              ),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _statusLabel(project.status, l10n),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // الوصف
                        if (project.description != null &&
                            project.description!.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            project.description!,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.7,
                              color: _bodyColor,
                            ),
                          ),
                        ],

                        // مواقع المشروع
                        if (locations.isNotEmpty) ...[
                          const SizedBox(height: 28),

                          Text(
                            l10n.projectLocations,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: _titleColor,
                            ),
                          ),

                          const SizedBox(height: 8),

                          for (var i = 0; i < locations.length; i++) ...[
                            if (i > 0)
                              const Divider(height: 1, color: _dividerColor),

                            InkWell(
                              onTap: () {
                                context.push(
                                  '/home/map?locationId=${locations[i].id}&projectId=$projectId',
                                );
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_rounded,
                                      size: 26,
                                      color: _primary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        locations[i].name!,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          height: 1.4,
                                          color: _titleColor,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 14,
                                      color: _mutedColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],

                        // صور المشروع
                        if (images.isNotEmpty) ...[
                          const SizedBox(height: 28),

                          Text(
                            l10n.projectImages,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: _titleColor,
                            ),
                          ),

                          const SizedBox(height: 12),

                          SizedBox(
                            height: 96,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: images.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                return AspectRatio(
                                  aspectRatio: 4 / 3,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: _buildNetworkImage(
                                      images[index].url,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),

            // زر التبرع
            DecoratedBox(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _dividerColor)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () {
                      // TODO: ربط صفحة التبرع بالمشروع الحالي.
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(l10n.donateToProject),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkImage(String? url, {required BoxFit fit}) {
    if (url == null || url.trim().isEmpty) {
      return const ColoredBox(
        color: _placeholderColor,
        child: Center(
          child: Icon(Icons.image_outlined, size: 36, color: _mutedColor),
        ),
      );
    }

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return const ColoredBox(
          color: _placeholderColor,
          child: Center(
            child: CircularProgressIndicator(strokeWidth: 2.5, color: _primary),
          ),
        );
      },
      errorBuilder: (_, _, _) {
        return const ColoredBox(
          color: _placeholderColor,
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 36,
              color: _mutedColor,
            ),
          ),
        );
      },
    );
  }
}
