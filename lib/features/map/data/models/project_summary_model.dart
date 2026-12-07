import '../../domain/entities/project_summary_entity.dart';

class ProjectSummaryModel {
  final int id;
  final String? title;

  const ProjectSummaryModel({
    required this.id,
    this.title,
  });

  factory ProjectSummaryModel.fromJson(Map<String, dynamic> json) {
    return ProjectSummaryModel(
      id: json['id'] as int,
      title: json['title'] as String?,
    );
  }

  ProjectSummaryEntity toEntity() {
    return ProjectSummaryEntity(
      id: id,
      title: title,
    );
  }
}
