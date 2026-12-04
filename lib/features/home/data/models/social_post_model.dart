import 'package:hand_proj/features/home/domain/entities/social_post_entity.dart';

class SocialPostModel {
  final int id;
  final String platform;
  final String? title;
  final String url;
  final DateTime publishedAt;

  const SocialPostModel({
    required this.id,
    required this.platform,
    this.title,
    required this.url,
    required this.publishedAt,
  });

  factory SocialPostModel.fromJson(Map<String, dynamic> json) {
    return SocialPostModel(
      id: json['id'] as int,
      platform: json['platform'] as String,
      title: json['title'] as String?,
      url: json['url'] as String,
      publishedAt: DateTime.parse(json['published_at'] as String),
    );
  }

  SocialPostEntity toEntity() {
    return SocialPostEntity(
      id: id,
      platform: platform,
      title: title,
      url: url,
      publishedAt: publishedAt,
    );
  }
}
