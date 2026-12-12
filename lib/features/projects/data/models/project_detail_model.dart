import '../../../../core/network/api_endpoints.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';

import '../../domain/entities/project_detail_entity.dart';
import 'project_image_model.dart';
import 'project_location_model.dart';

class ProjectDetailModel {
  final int id;
  final String? title;
  final String? description;
  final ProjectStatus status;
  final String? coverImageUrl;
  final List<ProjectLocationModel> locations;
  final List<ProjectImageModel> images;

  const ProjectDetailModel({
    required this.id,
    this.title,
    this.description,
    required this.status,
    this.coverImageUrl,
    required this.locations,
    required this.images,
  });

  factory ProjectDetailModel.fromJson(Map<String, dynamic> json) {
    return ProjectDetailModel(
      id: json['id'] as int,
      title: json['title'] as String?,
      description: json['description'] as String?,
      status: ProjectStatus.fromValue(json['status'] as String),
      coverImageUrl: ApiEndpoints.resolveUrl(
        json['cover_image_url'] as String?,
      ),
      locations: (json['locations'] as List? ?? [])
          .map((e) => ProjectLocationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      images: (json['images'] as List? ?? [])
          .map((e) => ProjectImageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  ProjectDetailEntity toEntity() {
    return ProjectDetailEntity(
      id: id,
      title: title,
      description: description,
      status: status,
      coverImageUrl: coverImageUrl,
      locations: locations.map((e) => e.toEntity()).toList(),
      images: images.map((e) => e.toEntity()).toList(),
    );
  }
}
