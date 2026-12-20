import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/home_model.dart';

class HomeRemoteDataSource {
  final Dio dio;

  HomeRemoteDataSource(this.dio);

  Future<HomeModel> getHomeData({required String language}) async {
    print('[HOME URL] ${ApiEndpoints.baseUrl}');
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.home,
        queryParameters: {'lang': language},
      );

      final data = response.data?['data'] as Map<String, dynamic>;
      print('[HOME DEBUG] indicators: ${data['indicators']}');
      // return HomeModel.fromJson(data);

      try {
  return HomeModel.fromJson(data);
} catch (e, stackTrace) {
  print('[HOME PARSING ERROR] $e');
  print(stackTrace);
  rethrow;
}
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
