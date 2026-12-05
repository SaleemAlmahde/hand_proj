import 'package:hand_proj/features/home/domain/entities/project_status.dart';

import '../entities/project_detail_entity.dart';
import '../entities/projects_page_entity.dart';

abstract class ProjectsRepository {
  Future<ProjectsPageEntity> getProjects({
    required String language,
    ProjectStatus? status,
    int page = 1,
  });

  Future<ProjectDetailEntity> getProjectDetails({
    required int id,
    required String language,
  });
}
