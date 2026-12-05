import 'package:dio/dio.dart';
import 'package:hand_proj/features/home/data/models/project_card_model.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/projects_page_entity.dart';
import '../models/project_detail_model.dart';

class ProjectsRemoteDataSource {
  final Dio dio;

  ProjectsRemoteDataSource(this.dio);

  Future<ProjectsPageEntity> getProjects({
    required String language,
    ProjectStatus? status,
    int page = 1,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.projects,
        queryParameters: {
          'lang': language,
          'page': page,
          if (status != null) 'status': status.name,
        },
      );

      final body = response.data ?? {};
      final rawItems = body['data'] as List? ?? [];
      final meta = body['meta'] as Map<String, dynamic>? ?? {};

      final items = rawItems
          .map((e) => ProjectCardModel.fromJson(e as Map<String, dynamic>))
          .map((m) => m.toEntity())
          .toList();

      return ProjectsPageEntity(
        items: items,
        currentPage: (meta['current_page'] as num?)?.toInt() ?? page,
        lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
        total: (meta['total'] as num?)?.toInt() ?? items.length,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ProjectDetailModel> getProjectDetails({
    required int id,
    required String language,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.projectDetails(id),
        queryParameters: {'lang': language},
      );

      final data = response.data?['data'] as Map<String, dynamic>;
      return ProjectDetailModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
