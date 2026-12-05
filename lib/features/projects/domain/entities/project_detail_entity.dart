import 'package:hand_proj/features/home/domain/entities/project_status.dart';

import 'project_image_entity.dart';
import 'project_location_entity.dart';

class ProjectDetailEntity {
  final int id;
  final String? title;
  final String? description;
  final ProjectStatus status;
  final String? coverImageUrl;
  final List<ProjectLocationEntity> locations;
  final List<ProjectImageEntity> images;

  const ProjectDetailEntity({
    required this.id,
    this.title,
    this.description,
    required this.status,
    this.coverImageUrl,
    required this.locations,
    required this.images,
  });
}
