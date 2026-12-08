import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/project_image_entity.dart';

class ProjectImageModel {
  final int id;
  final String? url;

  const ProjectImageModel({
    required this.id,
    this.url,
  });

  factory ProjectImageModel.fromJson(Map<String, dynamic> json) {
    return ProjectImageModel(
      id: json['id'] as int,
      url: ApiEndpoints.resolveUrl(json['url'] as String?),
    );
  }

  ProjectImageEntity toEntity() {
    return ProjectImageEntity(
      id: id,
      url: url,
    );
  }
}
