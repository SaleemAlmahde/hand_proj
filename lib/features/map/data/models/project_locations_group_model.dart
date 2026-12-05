import 'package:hand_proj/features/projects/data/models/project_location_model.dart';

import '../../domain/entities/project_locations_group_entity.dart';

class ProjectLocationsGroupModel {
  final int projectId;
  final List<ProjectLocationModel> locations;

  const ProjectLocationsGroupModel({
    required this.projectId,
    required this.locations,
  });

  factory ProjectLocationsGroupModel.fromJson(Map<String, dynamic> json) {
    return ProjectLocationsGroupModel(
      projectId: json['project_id'] as int,
      locations: (json['locations'] as List? ?? [])
          .map((e) => ProjectLocationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  ProjectLocationsGroupEntity toEntity() {
    return ProjectLocationsGroupEntity(
      projectId: projectId,
      locations: locations.map((e) => e.toEntity()).toList(),
    );
  }
}
