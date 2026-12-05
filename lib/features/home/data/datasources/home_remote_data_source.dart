import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/home_model.dart';

class HomeRemoteDataSource {
  final Dio dio;

  HomeRemoteDataSource(this.dio);

  Future<HomeModel> getHomeData({required String language}) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.home,
        queryParameters: {'lang': language},
      );

      final data = response.data?['data'] as Map<String, dynamic>;
      return HomeModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
