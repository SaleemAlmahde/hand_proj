import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/features/home/presentation/providers/home_providers.dart';
import 'package:hand_proj/features/projects/presentation/providers/projects_providers.dart';
import 'package:hand_proj/features/projects/presentation/widgets/project_card.dart';
import 'package:hand_proj/features/projects/presentation/widgets/project_filters.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  static const Color primary = Color(0xFF0E7C86);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final projectsAsync = ref.watch(projectsListProvider);
    final selectedStatus = ref.watch(projectStatusFilterProvider);
    final homeAsync = ref.watch(homeDataProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Column(
        children: [
          PageAppBar(title: l10n.projects, showBack: false),

          ProjectsFilter(
            selectedStatus: selectedStatus,
            onChanged: (status) {
              ref.read(projectStatusFilterProvider.notifier).select(status);
            },
          ),

          Expanded(
            child: homeAsync.when(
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
                          // ref.invalidate(projectsListProvider);
                          ref.invalidate(homeDataProvider);
                        },
                        child: Text(l10n.tryAgain),
                      ),
                    ],
                  ),
                ),
              ),
              data: (page) {
                // final projects = page.items;
                final allProjects = page.latestProjects;

                final projects = selectedStatus == null
                    ? allProjects
                    : allProjects
                          .where(
                            (project) => project.status == selectedStatus,
                          )
                          .toList();

                if (projects.isEmpty) {
                  return Center(child: Text(l10n.noProjectsFound));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: projects.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final project = projects[index];

                    return ProjectCard(
                      project: project,
                      onTap: () {
                        context.push('/projects/details/${project.id}');
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
