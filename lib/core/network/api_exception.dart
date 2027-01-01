import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String code;
  final String? message;
  final String? messageAr;
  final String? messageEn;
  final int? statusCode;
  final int? retryAfter;
  final Map<String, List<String>> fieldErrors;

  const ApiException({
    required this.code,
    this.message,
    this.messageAr,
    this.messageEn,
    this.statusCode,
    this.retryAfter,
    this.fieldErrors = const {},
  });

  factory ApiException.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    final headerRetryAfter = int.tryParse(
      error.response?.headers.value('retry-after') ?? '',
    );

    if (data is Map<String, dynamic>) {
      final code =
          (data['code'] as String?) ??
          (statusCode == 429 ? 'TOO_MANY_REQUESTS' : 'UNKNOWN_ERROR');
      final rawErrors = data['errors'];
      final parsedErrors = <String, List<String>>{};

      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          if (value is List) {
            parsedErrors[key.toString()] = value
                .map((e) {
                  if (e is Map) {
                    return (e['message'] ?? e['code'] ?? '').toString();
                  }
                  return e.toString();
                })
                .where((s) => s.isNotEmpty)
                .toList();
          } else if (value is Map) {
            final msg = (value['message'] ?? value['code'] ?? '').toString();
            if (msg.isNotEmpty) {
              parsedErrors[key.toString()] = [msg];
            }
          } else if (value != null) {
            parsedErrors[key.toString()] = [value.toString()];
          }
        });
      }

      return ApiException(
        code: code,
        message: data['message'] as String?,
        messageAr: data['message_ar'] as String?,
        messageEn: data['message_en'] as String?,
        statusCode: statusCode,
        retryAfter: (data['retry_after'] as num?)?.toInt() ?? headerRetryAfter,
        fieldErrors: parsedErrors,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return ApiException(
        code: 'NETWORK_ERROR',
        messageAr: 'تعذّر الاتصال بالخادم، تحقق من الإنترنت',
        messageEn: 'Could not connect to the server',
        statusCode: statusCode,
      );
    }

    if (error.type == DioExceptionType.cancel) {
      return ApiException(
        code: 'REQUEST_CANCELLED',
        messageAr: 'تم إلغاء الطلب',
        messageEn: 'Request was cancelled',
        statusCode: statusCode,
      );
    }

    if (error.type == DioExceptionType.badCertificate) {
      return ApiException(
        code: 'SSL_ERROR',
        messageAr: 'تعذّر التحقق من أمان الاتصال بالخادم',
        messageEn: 'Could not verify server security certificate',
        statusCode: statusCode,
      );
    }

    if (statusCode == 429) {
      return ApiException(
        code: 'TOO_MANY_REQUESTS',
        statusCode: statusCode,
        retryAfter: headerRetryAfter,
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return ApiException(
        code: 'SERVER_ERROR',
        messageAr: 'حدث خطأ في الخادم، حاول لاحقاً',
        messageEn: 'Server error, please try again later',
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

  String? get firstValidationError {
    for (final list in fieldErrors.values) {
      if (list.isNotEmpty) return list.first;
    }
    return null;
  }

  String messageFor(String languageCode) {
    final isAr = languageCode == 'ar';

    if (isAr && messageAr != null && messageAr!.isNotEmpty) {
      return messageAr!;
    }
    if (!isAr && messageEn != null && messageEn!.isNotEmpty) {
      return messageEn!;
    }

    switch (code) {
      case 'CREDENTIALS_INVALID':
        return isAr
            ? 'بيانات الدخول غير صحيحة'
            : 'The provided credentials are incorrect.';
      case 'RESET_CODE_INVALID':
        return isAr
            ? 'رمز التحقق غير صحيح أو منتهي الصلاحية'
            : 'The reset code is invalid or has expired.';
      case 'VALIDATION_FAILED':
        final raw = firstValidationError;
        if (raw == null || raw.isEmpty) {
          return isAr
              ? 'يرجى التحقق من البيانات المدخلة'
              : 'The given data was invalid.';
        }
        return _localizeValidationMessage(raw, isAr);
      case 'FORBIDDEN':
        return isAr
            ? 'ليس لديك صلاحية تنفيذ هذا الإجراء'
            : 'You do not have permission to perform this action.';
      case 'SERVER_ERROR':
        return isAr
            ? 'حدث خطأ في الخادم، حاول لاحقاً'
            : 'Server error, please try again later.';
      case 'REQUEST_CANCELLED':
        return isAr ? 'تم إلغاء الطلب' : 'Request was cancelled.';
      case 'SSL_ERROR':
        return isAr
            ? 'تعذّر التحقق من أمان الاتصال بالخادم'
            : 'Could not verify server security certificate.';
      case 'TOO_MANY_REQUESTS':
      case 'TOO_MANY_ATTEMPTS':
        final secs = retryAfter ?? 60;
        return isAr
            ? 'محاولات كثيرة جداً، حاول بعد $secs ثانية'
            : 'Too many attempts. Try again in $secs seconds.';
      case 'UNAUTHENTICATED':
        return isAr
            ? 'يرجى تسجيل الدخول للمتابعة'
            : 'Please sign in to continue.';
      case 'NOT_FOUND':
        return isAr ? 'العنصر المطلوب غير موجود' : 'Resource not found.';
      case 'REQUEST_NOT_FOUND':
        return isAr
            ? 'لم يتم العثور على طلب كفالة بهذا الرقم'
            : 'Sponsorship request not found.';
      case 'NETWORK_ERROR':
        return isAr
            ? 'تعذّر الاتصال بالخادم، تحقق من الإنترنت'
            : 'Could not connect to the server.';
      default:
        return message ??
            (isAr ? 'حدث خطأ غير متوقع' : 'An unexpected error occurred.');
    }
  }

  String _localizeValidationMessage(String raw, bool isAr) {
    if (!isAr) return raw;
    final lower = raw.toLowerCase();
    if (lower.contains('email') && lower.contains('valid')) {
      return 'البريد الإلكتروني غير صالح';
    }
    if (lower.contains('phone') &&
        (lower.contains('format') ||
            lower.contains('regex') ||
            lower.contains('valid'))) {
      return 'أدخل بريد إلكتروني صحيح أو رقم هاتف دولي (مثال: +963...)';
    }
    if (lower.contains('already been taken') || lower.contains('unique')) {
      return 'هذا الحساب مسجّل مسبقاً';
    }
    if (lower.contains('at least 8')) {
      return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
    }
    if (lower.contains('confirmation')) {
      return 'كلمتا المرور غير متطابقتين';
    }
    if (lower.contains('required')) {
      return 'يرجى تعبئة جميع الحقول المطلوبة';
    }
    return raw;
  }

  @override
  String toString() => 'ApiException($code, status: $statusCode)';
}
