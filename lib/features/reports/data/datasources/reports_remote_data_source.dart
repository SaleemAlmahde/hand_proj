import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/annual_report_model.dart';

class ReportsRemoteDataSource {
  final Dio dio;

  ReportsRemoteDataSource(this.dio);

  Future<List<AnnualReportModel>> getAnnualReports({
    required String language,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.annualReports,
        queryParameters: {'lang': language},
      );

      final items = response.data?['data'] as List? ?? [];
      return items
          .map((e) => AnnualReportModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
