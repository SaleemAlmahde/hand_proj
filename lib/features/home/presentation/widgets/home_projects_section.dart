
import 'package:hand_proj/features/home/domain/entities/project_card_entity.dart';
import 'package:hand_proj/features/projects/presentation/widgets/project_card.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeProjectsSection extends StatelessWidget {
  final List<ProjectCardEntity> projects;

  const HomeProjectsSection({
    super.key,
    required this.projects,
  });

  static const Color titleColor = Color(0xFF1F2D3D);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'أحدث المشاريع',
              style: TextStyle(
                color: titleColor,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: projects.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, index) {
                final project = projects[index];

                return ProjectCard(
                  project: project,
                  onTap: () {
                    context.push('/projects/details/${project.id}');
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
