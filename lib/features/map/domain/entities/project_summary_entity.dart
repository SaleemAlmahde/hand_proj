import 'package:hand_proj/features/home/domain/entities/project_status.dart';

class ProjectSummaryEntity {
  final int id;
  final String? title;
  final ProjectStatus status;

  const ProjectSummaryEntity({
    required this.id,
    this.title,
    required this.status,
  });
}
