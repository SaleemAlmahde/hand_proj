import 'package:hand_proj/features/home/domain/entities/project_status.dart';

import '../../domain/entities/project_summary_entity.dart';

class ProjectSummaryModel {
  final int id;
  final String? title;
  final ProjectStatus status;

  const ProjectSummaryModel({
    required this.id,
    this.title,
    required this.status,
  });

  factory ProjectSummaryModel.fromJson(Map<String, dynamic> json) {
    return ProjectSummaryModel(
      id: json['id'] as int,
      title: json['title'] as String?,
      status: ProjectStatus.fromValue(json['status'] as String),
    );
  }

  ProjectSummaryEntity toEntity() {
    return ProjectSummaryEntity(
      id: id,
      title: title,
      status: status,
    );
  }
}
