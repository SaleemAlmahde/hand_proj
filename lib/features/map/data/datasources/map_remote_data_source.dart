import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/project_locations_group_model.dart';
import '../models/project_summary_model.dart';

class MapRemoteDataSource {
  final Dio dio;

  MapRemoteDataSource(this.dio);

  Future<List<ProjectLocationsGroupModel>> getLocations({
    required String language,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.locations,
        queryParameters: {'lang': language},
      );

      final items = response.data?['data'] as List? ?? [];
      return items
          .map((e) =>
              ProjectLocationsGroupModel.fromJson(e as Map<String, dynamic>))
          .toList();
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
