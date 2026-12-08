import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/story_detail_entity.dart';

class StoryDetailModel {
  final int id;
  final String? title;
  final String? imageUrl;
  final String? body;

  const StoryDetailModel({
    required this.id,
    this.title,
    this.imageUrl,
    this.body,
  });

  factory StoryDetailModel.fromJson(Map<String, dynamic> json) {
    return StoryDetailModel(
      id: json['id'] as int,
      title: json['title'] as String?,
      imageUrl: ApiEndpoints.resolveUrl(json['image_url'] as String?),
      body: json['body'] as String?,
    );
  }

  StoryDetailEntity toEntity() {
    return StoryDetailEntity(
      id: id,
      title: title,
      imageUrl: imageUrl,
      body: body,
    );
  }
}
