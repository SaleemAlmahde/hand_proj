import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';

class AuthUser {
  final int id;
  final String name;
  final String? email;
  final String? phone;

  const AuthUser({
    required this.id,
    required this.name,
    this.email,
    this.phone,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
  };
}

class AuthState {
  final AuthUser? user;
  final String? token;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.token,
    this.isLoading = false,
    this.errorMessage,
  });

  bool get isAuthenticated => token != null && token!.isNotEmpty;

  AuthState copyWith({
    AuthUser? user,
    String? token,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearAuth = false,
  }) {
    return AuthState(
      user: clearAuth ? null : (user ?? this.user),
      token: clearAuth ? null : (token ?? this.token),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  @override
  AuthState build() {
    Future.microtask(_restoreSession);
    return const AuthState();
  }

  Dio get _dio => ref.read(dioProvider);

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);
    final savedUserRaw = prefs.getString(_userKey);
    if (savedToken == null || savedToken.isEmpty || savedUserRaw == null) {
      return;
    }

    try {
      final userMap = jsonDecode(savedUserRaw) as Map<String, dynamic>;
      _dio.options.headers['Authorization'] = 'Bearer $savedToken';
      state = state.copyWith(
        token: savedToken,
        user: AuthUser.fromJson(userMap),
      );

      // Verify token validity in background
      await _dio.get<Map<String, dynamic>>('/user');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _clearLocalSession();
      }
    } catch (_) {
      // Keep cached session on transient offline errors
    }
  }

  Future<void> _saveSession(String token, AuthUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> _clearLocalSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    _dio.options.headers.remove('Authorization');
    state = state.copyWith(clearAuth: true, clearError: true);
  }

  Future<bool> login({
    required String login,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.authLogin,
        data: {'login': login.trim(), 'password': password},
      );
      final data = response.data ?? {};
      final token = data['token'] as String?;
      final userJson = data['user'] as Map<String, dynamic>?;
      if (token == null || userJson == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: data['message'] as String? ?? 'Login failed',
        );
        return false;
      }

      final user = AuthUser.fromJson(userJson);
      _dio.options.headers['Authorization'] = 'Bearer $token';
      await _saveSession(token, user);
      state = state.copyWith(isLoading: false, token: token, user: user);
      return true;
    } on DioException catch (e) {
      final lang = ref.read(localeProvider).languageCode;
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiException.fromDioException(e).messageFor(lang),
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String contact,
    required String password,
    required String passwordConfirmation,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final trimmed = contact.trim();
      final isEmail = trimmed.contains('@');
      final payload = <String, dynamic>{
        'name': name.trim(),
        if (isEmail) 'email': trimmed else 'phone': trimmed,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };

      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.authRegister,
        data: payload,
      );
      final data = response.data ?? {};
      final token = data['token'] as String?;
      final userJson = data['user'] as Map<String, dynamic>?;
      if (token == null || userJson == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: data['message'] as String? ?? 'Registration failed',
        );
        return false;
      }

      final user = AuthUser.fromJson(userJson);
      _dio.options.headers['Authorization'] = 'Bearer $token';
      await _saveSession(token, user);
      state = state.copyWith(isLoading: false, token: token, user: user);
      return true;
    } on DioException catch (e) {
      final lang = ref.read(localeProvider).languageCode;
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiException.fromDioException(e).messageFor(lang),
      );
      return false;
    }
  }

  Future<bool> forgotPassword({required String login}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final lang = ref.read(localeProvider).languageCode;
    try {
      await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.authForgotPassword,
        data: {'login': login.trim(), 'lang': lang},
      );
      state = state.copyWith(isLoading: false);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiException.fromDioException(e).messageFor(lang),
      );
      return false;
    }
  }

  Future<String?> verifyOtp({
    required String login,
    required String otp,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final lang = ref.read(localeProvider).languageCode;
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.authVerifyOtp,
        data: {'login': login.trim(), 'otp': otp.trim(), 'lang': lang},
      );
      final data = response.data ?? {};
      final resetToken = data['reset_token'] as String?;
      if (resetToken == null || resetToken.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: lang == 'ar'
              ? 'رمز التحقق غير صحيح أو منتهي الصلاحية'
              : 'The reset code is invalid or has expired.',
        );
        return null;
      }
      state = state.copyWith(isLoading: false);
      return resetToken;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiException.fromDioException(e).messageFor(lang),
      );
      return null;
    }
  }

  Future<bool> resetPassword({
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final lang = ref.read(localeProvider).languageCode;
    try {
      await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.authResetPassword,
        data: {
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
        options: Options(headers: {'Authorization': 'Bearer $resetToken'}),
      );
      state = state.copyWith(isLoading: false);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiException.fromDioException(e).messageFor(lang),
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      if (state.isAuthenticated) {
        await _dio.post<void>(ApiEndpoints.authLogout);
      }
    } catch (_) {
      // Ignore network errors on logout and clear local session
    } finally {
      await _clearLocalSession();
    }
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
