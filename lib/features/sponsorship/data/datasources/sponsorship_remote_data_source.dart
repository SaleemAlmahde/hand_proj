import 'package:dio/dio.dart';
import 'package:hand_proj/core/network/api_endpoints.dart';
import 'package:hand_proj/core/network/api_exception.dart';

import '../models/sponsorship_request_model.dart';

class SponsorshipRemoteDataSource {
  const SponsorshipRemoteDataSource(this._dio);

  final Dio _dio;

  Future<SponsorshipRequestModel> submitRequest({
    required String name,
    String? phone,
    String? email,
    int? orphansCount,
    String? message,
  }) async {
    final body = <String, dynamic>{'name': name.trim()};

    final trimmedPhone = phone?.trim();
    if (trimmedPhone != null && trimmedPhone.isNotEmpty) {
      body['phone'] = trimmedPhone;
    }

    final trimmedEmail = email?.trim();
    if (trimmedEmail != null && trimmedEmail.isNotEmpty) {
      body['email'] = trimmedEmail;
    }

    if (orphansCount != null) {
      body['orphans_count'] = orphansCount;
    }

    final trimmedMessage = message?.trim();
    if (trimmedMessage != null && trimmedMessage.isNotEmpty) {
      body['message'] = trimmedMessage;
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.sponsorshipRequests,
        data: body,
      );
      final data = response.data!['data'] as Map<String, dynamic>;
      return SponsorshipRequestModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<SponsorshipRequestModel> trackRequest(String code) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.sponsorshipRequestStatus,
        data: {'code': code.trim()},
      );
      final data = response.data!['data'] as Map<String, dynamic>;
      return SponsorshipRequestModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
