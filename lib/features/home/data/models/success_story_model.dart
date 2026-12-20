import 'package:hand_proj/core/network/api_endpoints.dart';
import 'package:hand_proj/features/home/domain/entities/success_story_entity.dart';

class SuccessStoryModel {
  final int id;
  final String title;
  final String? imageUrl;

  const SuccessStoryModel({
    required this.id,
    required this.title,
    this.imageUrl,
  });

  factory SuccessStoryModel.fromJson(Map<String, dynamic> json) {
  return SuccessStoryModel(
    id: json['id'] as int,
    title: json['title'] as String,
    imageUrl: ApiEndpoints.resolveUrl(json['image_url'] as String?),
  );
}

  SuccessStoryEntity toEntity() {
    return SuccessStoryEntity(id: id, title: title, imageUrl: imageUrl);
  }
}
