import '../../../../core/network/api_endpoints.dart';
import 'package:hand_proj/features/home/domain/entities/project_card_entity.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';

class ProjectCardModel {
  final int id;
  final String? title;
  final ProjectStatus status;
  final String? coverImageUrl;

  const ProjectCardModel({
    required this.id,
    this.title,
    required this.status,
    this.coverImageUrl,
  });

  factory ProjectCardModel.fromJson(Map<String, dynamic> json) {
    return ProjectCardModel(
      id: json['id'] as int,
      title: json['title'] as String?,
      status: ProjectStatus.fromValue(json['status'] as String),
      coverImageUrl: ApiEndpoints.resolveUrl(
        json['cover_image_url'] as String?,
      ),
    );
  }

  ProjectCardEntity toEntity() {
    return ProjectCardEntity(
      id: id,
      title: title,
      status: status,
      coverImageUrl: coverImageUrl,
    );
  }
}
