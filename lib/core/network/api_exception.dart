import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String code;
  final String? messageAr;
  final String? messageEn;
  final int? statusCode;

  const ApiException({
    required this.code,
    this.messageAr,
    this.messageEn,
    this.statusCode,
  });

  factory ApiException.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      return ApiException(
        code: (data['code'] as String?) ?? 'UNKNOWN_ERROR',
        messageAr: data['message_ar'] as String?,
        messageEn: data['message_en'] as String?,
        statusCode: statusCode,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return ApiException(
        code: 'NETWORK_ERROR',
        messageAr: 'تعذّر الاتصال بالخادم',
        messageEn: 'Could not connect to the server',
        statusCode: statusCode,
      );
    }

    return ApiException(
      code: 'UNKNOWN_ERROR',
      messageAr: 'حدث خطأ غير متوقع',
      messageEn: 'An unexpected error occurred',
      statusCode: statusCode,
    );
  }

  String messageFor(String languageCode) {
    if (languageCode == 'ar') {
      return messageAr ?? messageEn ?? code;
    }
    return messageEn ?? messageAr ?? code;
  }

  @override
  String toString() => 'ApiException($code, status: $statusCode)';
}
