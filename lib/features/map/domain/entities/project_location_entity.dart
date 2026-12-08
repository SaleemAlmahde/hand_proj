import 'package:hand_proj/features/map/domain/entities/project_summary_entity.dart';

class ProjectLocationEntity {
  final int id;
  final String? name;
  final double latitude;
  final double longitude;
  final ProjectSummaryEntity project;

  const ProjectLocationEntity({
    required this.id,
    this.name,
    required this.latitude,
    required this.longitude,
    required this.project,
  });
}
