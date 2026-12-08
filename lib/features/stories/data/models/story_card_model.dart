import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/story_card_entity.dart';

class StoryCardModel {
  final int id;
  final String? title;
  final String? imageUrl;

  const StoryCardModel({
    required this.id,
    this.title,
    this.imageUrl,
  });

  factory StoryCardModel.fromJson(Map<String, dynamic> json) {
    return StoryCardModel(
      id: json['id'] as int,
      title: json['title'] as String?,
      imageUrl: ApiEndpoints.resolveUrl(json['image_url'] as String?),
    );
  }

  StoryCardEntity toEntity() {
    return StoryCardEntity(
      id: id,
      title: title,
      imageUrl: imageUrl,
    );
  }
}
