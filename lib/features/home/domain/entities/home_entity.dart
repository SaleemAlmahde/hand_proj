import 'package:hand_proj/features/home/domain/entities/indicator_entity.dart';
import 'package:hand_proj/features/home/domain/entities/map_marker_entity.dart';
import 'package:hand_proj/features/home/domain/entities/organization_entity.dart';
import 'package:hand_proj/features/home/domain/entities/project_card_entity.dart';
import 'package:hand_proj/features/home/domain/entities/social_post_entity.dart';
import 'package:hand_proj/features/home/domain/entities/success_story_entity.dart';

class HomeEntity {
  final OrganizationEntity? organization;
  final List<MapMarkerEntity> latestProjectLocations;
  final List<IndicatorEntity> indicators;
  final List<ProjectCardEntity> latestProjects;
  final List<SocialPostEntity> socialPosts;
  final List<SuccessStoryEntity> successStories;

  const HomeEntity({
    this.organization,
    required this.latestProjectLocations,
    required this.indicators,
    required this.latestProjects,
    required this.socialPosts,
    required this.successStories,
  });
}
