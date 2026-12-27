import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/features/projects/presentation/providers/projects_providers.dart';
import 'package:hand_proj/features/projects/presentation/widgets/project_card.dart';
import 'package:hand_proj/features/projects/presentation/widgets/project_filters.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/refresh/app_refresh_indicator.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectsListProvider);
    final selectedStatus = ref.watch(projectStatusFilterProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: const PageAppBar(),
      body: Stack(
        children: [
          Positioned.fill(
            child: projectsAsync.when(
              skipLoadingOnReload: true,
              skipLoadingOnRefresh: true,
              loading: () => const Center(child: CircularProgressIndicator()),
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
                        l10n.errorLoadingProjects,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(projectsListProvider);
                        },
                        child: Text(l10n.tryAgain),
                      ),
                    ],
                  ),
                ),
              ),
              data: (page) {
                final projects = page.items;

                if (projects.isEmpty) {
                  return Center(child: Text(l10n.noProjectsFound));
                }

                return AppRefreshIndicator(
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      16,
                      76,
                      16,
                      MediaQuery.paddingOf(context).bottom + 24,
                    ),
                    itemCount: projects.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final project = projects[index];

                      return ProjectCard(
                        project: project,
                        onTap: () {
                          context.push(
                            '/projects/details/${project.id}',
                            extra: project.coverImageUrl,
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ProjectsFilter(
              selectedStatus: selectedStatus,
              onChanged: (status) {
                ref.read(projectStatusFilterProvider.notifier).select(status);
              },
            ),
          ),
        ],
      ),
    );
  }
}
