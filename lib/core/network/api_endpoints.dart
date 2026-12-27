import 'package:flutter/foundation.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static String get baseUrl {
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  static String? resolveUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    final origin = Uri.parse(baseUrl).origin;
    final path = url.startsWith('/') ? url : '/$url';
    return '$origin$path';
  }

  static const String home = '/home';
  static const String projects = '/projects';
  static String projectDetails(int id) => '/projects/$id';
  static String projectSummary(int id) => '/projects/$id/summary';
  static const String locations = '/locations';
  static const String successStories = '/success-stories';
  static String successStoryDetails(int id) => '/success-stories/$id';
  static const String annualReports = '/annual-reports';
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authLogout = '/auth/logout';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authVerifyOtp = '/auth/verify-otp';
  static const String authResetPassword = '/auth/reset-password';
  static const String meOverview = '/me/overview';
  static const String meDonations = '/me/donations';
  static const String meLinks = '/me/links';
  static const String sponsorshipRequests = '/sponsorship-requests';
static const String sponsorshipRequestStatus = '/sponsorship-requests/status';
}
