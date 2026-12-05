import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/story_card_model.dart';
import '../models/story_detail_model.dart';

class StoriesRemoteDataSource {
  final Dio dio;

  StoriesRemoteDataSource(this.dio);

  Future<List<StoryCardModel>> getStories({
    required String language,
    int page = 1,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.successStories,
        queryParameters: {'lang': language, 'page': page},
      );

      final items = response.data?['data'] as List? ?? [];
      return items
          .map((e) => StoryCardModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<StoryDetailModel> getStoryDetails({
    required int id,
    required String language,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.successStoryDetails(id),
        queryParameters: {'lang': language},
      );

      final data = response.data?['data'] as Map<String, dynamic>;
      return StoryDetailModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
