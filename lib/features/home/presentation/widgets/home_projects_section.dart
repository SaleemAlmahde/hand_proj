import 'package:go_router/go_router.dart';
import 'package:hand_proj/features/home/domain/entities/project_card_entity.dart';
import 'package:hand_proj/features/projects/presentation/widgets/project_card.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class HomeProjectsSection extends StatelessWidget {
  final List<ProjectCardEntity> projects;
  final VoidCallback? onViewAll;

  const HomeProjectsSection({
    super.key,
    required this.projects,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final cardWidth = (MediaQuery.sizeOf(context).width * 0.72).clamp(
      235.0,
      280.0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.latestProjects,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onViewAll ?? () => context.go('/projects'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Directionality.of(context) == TextDirection.rtl
                            ? 'عرض الكل'
                            : 'View all',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: projects.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final project = projects[index];

              return SizedBox(
                width: cardWidth,
                child: ProjectCard(
                  project: project,
                  isHomeCard: true,
                  onTap: () {
                    context.push(
                      '/home/projects/${project.id}',
                      extra: project.coverImageUrl,
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
