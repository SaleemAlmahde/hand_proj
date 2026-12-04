import 'package:hand_proj/features/home/domain/entities/project_status.dart';

class ProjectCardEntity {
  final int id;
  final String? title;
  final ProjectStatus status;
  final String? coverImageUrl;

  const ProjectCardEntity({
    required this.id,
    this.title,
    required this.status,
    this.coverImageUrl,
  });
}
