import '../../domain/entities/project_location_entity.dart';
import 'project_summary_model.dart';

class ProjectLocationModel {
  final int id;
  final String? name;
  final double latitude;
  final double longitude;
  final ProjectSummaryModel project;

  const ProjectLocationModel({
    required this.id,
    this.name,
    required this.latitude,
    required this.longitude,
    required this.project,
  });

  factory ProjectLocationModel.fromJson(Map<String, dynamic> json) {
    return ProjectLocationModel(
      id: json['id'] as int,
      name: json['name'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      project: ProjectSummaryModel.fromJson(
        json['project'] as Map<String, dynamic>,
      ),
    );
  }

  ProjectLocationEntity toEntity() {
    return ProjectLocationEntity(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      project: project.toEntity(),
    );
  }
}










































// import 'package:hand_proj/features/projects/data/models/project_location_model.dart';

// import '../../domain/entities/project_locations_group_entity.dart';

// class ProjectLocationsGroupModel {
//   final int projectId;
//   final List<ProjectLocationModel> locations;

//   const ProjectLocationsGroupModel({
//     required this.projectId,
//     required this.locations,
//   });

//   factory ProjectLocationsGroupModel.fromJson(Map<String, dynamic> json) {
//     return ProjectLocationsGroupModel(
//       projectId: json['project_id'] as int,
//       locations: (json['locations'] as List? ?? [])
//           .map((e) => ProjectLocationModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//   }

//   ProjectLocationsGroupEntity toEntity() {
//     return ProjectLocationsGroupEntity(
//       projectId: projectId,
//       locations: locations.map((e) => e.toEntity()).toList(),
//     );
//   }
// }
