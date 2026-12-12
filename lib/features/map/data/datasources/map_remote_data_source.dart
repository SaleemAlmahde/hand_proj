import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/project_location_model.dart';
import '../models/project_summary_model.dart';

class MapRemoteDataSource {
  final Dio dio;

  MapRemoteDataSource(this.dio);

  Future<List<ProjectLocationModel>> getLocations({
    required String language,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.locations,
        queryParameters: {'lang': language},
      );

      final groups = response.data?['data'] as List? ?? [];
      final projectIds = groups
          .map((g) => (g as Map<String, dynamic>)['project_id'] as int)
          .toSet()
          .toList();

      final summariesList = await Future.wait(
        projectIds.map(
          (id) => getProjectSummary(projectId: id, language: language),
        ),
      );
      final summaries = <int, ProjectSummaryModel>{
        for (var i = 0; i < projectIds.length; i++)
          projectIds[i]: summariesList[i],
      };

      final result = <ProjectLocationModel>[];
      for (final rawGroup in groups) {
        final group = rawGroup as Map<String, dynamic>;
        final projectId = group['project_id'] as int;
        final summary = summaries[projectId]!;
        final locs = group['locations'] as List? ?? [];

        for (final rawLoc in locs) {
          final loc = rawLoc as Map<String, dynamic>;
          result.add(
            ProjectLocationModel(
              id: loc['id'] as int,
              name: loc['name'] as String?,
              latitude: ((loc['lat'] ?? loc['latitude']) as num).toDouble(),
              longitude: ((loc['lng'] ?? loc['longitude']) as num).toDouble(),
              project: summary,
            ),
          );
        }
      }
      return result;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ProjectSummaryModel> getProjectSummary({
    required int projectId,
    required String language,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.projectSummary(projectId),
        queryParameters: {'lang': language},
      );

      final data = response.data?['data'] as Map<String, dynamic>;
      return ProjectSummaryModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
