import 'package:hand_proj/features/projects/domain/entities/project_location_entity.dart';

class ProjectLocationsGroupEntity {
  final int projectId;
  final List<ProjectLocationEntity> locations;

  const ProjectLocationsGroupEntity({
    required this.projectId,
    required this.locations,
  });
}
