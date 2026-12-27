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
      return _parseResponse(response);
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
      return _parseResponse(response);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  SponsorshipRequestModel _parseResponse(
    Response<Map<String, dynamic>> response,
  ) {
    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(
        code: 'INVALID_RESPONSE',
        messageAr: 'استجابة غير صالحة من الخادم',
        messageEn: 'Invalid response from server.',
        statusCode: response.statusCode,
      );
    }

    try {
      return SponsorshipRequestModel.fromJson(data);
    } on FormatException catch (e) {
      throw ApiException(
        code: 'INVALID_RESPONSE',
        message: e.message,
        messageAr: 'استجابة غير صالحة من الخادم',
        messageEn: 'Invalid response from server.',
        statusCode: response.statusCode,
      );
    }
  }
}
