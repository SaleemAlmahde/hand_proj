import 'package:hand_proj/features/home/domain/entities/project_card_entity.dart';

class ProjectsPageEntity {
  final List<ProjectCardEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const ProjectsPageEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });
}
