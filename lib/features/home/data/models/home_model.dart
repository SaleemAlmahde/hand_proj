import 'package:hand_proj/features/home/data/models/success_story_model.dart';
import 'package:hand_proj/features/home/domain/entities/home_entity.dart';

import 'indicator_model.dart';
import 'map_marker_model.dart';
import 'organization_model.dart';
import 'project_card_model.dart';
import 'social_post_model.dart';

class HomeModel {
  final OrganizationModel? organization;
  final List<MapMarkerModel> latestProjectLocations;
  final List<IndicatorModel> indicators;
  final List<ProjectCardModel> latestProjects;
  final List<SocialPostModel> socialPosts;
  final List<SuccessStoryModel> successStories;

  const HomeModel({
    this.organization,
    required this.latestProjectLocations,
    required this.indicators,
    required this.latestProjects,
    required this.socialPosts,
    required this.successStories,
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    return HomeModel(
      organization: json['organization'] != null
          ? OrganizationModel.fromJson(
              json['organization'] as Map<String, dynamic>,
            )
          : null,

      latestProjectLocations: (json['latest_project_locations'] as List? ?? [])
          .map((item) => MapMarkerModel.fromJson(item as Map<String, dynamic>))
          .toList(),

      indicators: (json['indicators'] as List? ?? [])
          .map((item) => IndicatorModel.fromJson(item as Map<String, dynamic>))
          .toList(),

      latestProjects: (json['latest_projects'] as List? ?? [])
          .map(
            (item) => ProjectCardModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),

      socialPosts: (json['social_posts'] as List? ?? [])
          .map((item) => SocialPostModel.fromJson(item as Map<String, dynamic>))
          .toList(),

      successStories: (json['success_stories'] as List? ?? [])
          .map((item) => SuccessStoryModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  HomeEntity toEntity() {
    return HomeEntity(
      organization: organization?.toEntity(),
      latestProjectLocations: latestProjectLocations
          .map((e) => e.toEntity())
          .toList(),
      indicators: indicators.map((e) => e.toEntity()).toList(),
      latestProjects: latestProjects.map((e) => e.toEntity()).toList(),
      socialPosts: socialPosts.map((e) => e.toEntity()).toList(),
      successStories: successStories.map((e) => e.toEntity()).toList()
    );
  }
}
