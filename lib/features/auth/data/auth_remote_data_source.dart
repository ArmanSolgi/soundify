import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import 'models/auth_tokens.dart';
import 'models/login_response.dart';
import 'models/otp_request_response.dart';
import 'models/otp_verify_response.dart';
import 'models/password_reset_response.dart';
import 'models/register_response.dart';
import 'models/user_model.dart';

final class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.request<dynamic>(
      path: '/auth/login',
      options: _postOptions(),
      data: {
        'email': email,
        'password': password,
      },
    );

    return LoginResponse.fromJson(_asJsonMap(response.data));
  }

  Future<RegisterResponse> register({
    required String email,
    required String username,
    required String password,
    String? displayName,
  }) async {
    final data = <String, dynamic>{
      'email': email,
      'username': username,
      'password': password,
    };

    if (displayName != null) {
      data['display_name'] = displayName;
    }

    final response = await _apiClient.request<dynamic>(
      path: '/auth/register',
      options: _postOptions(),
      data: data,
    );

    return RegisterResponse.fromJson(_asJsonMap(response.data));
  }

  Future<OtpRequestResponse> requestVerificationOtp({
    required String email,
  }) async {
    final response = await _apiClient.request<dynamic>(
      path: '/auth/otp/request',
      options: _postOptions(),
      data: {
        'email': email,
      },
    );

    return OtpRequestResponse.fromJson(_asJsonMap(response.data));
  }

  Future<OtpVerifyResponse> verifyOtp({
    required String email,
    required String code,
  }) async {
    final response = await _apiClient.request<dynamic>(
      path: '/auth/otp/verify',
      options: _postOptions(),
      data: {
        'email': email,
        'code': code,
      },
    );

    return OtpVerifyResponse.fromJson(_asJsonMap(response.data));
  }

  Future<AuthTokens> refreshTokens({
    required String refreshToken,
  }) async {
    final response = await _apiClient.request<dynamic>(
      path: '/auth/token/refresh',
      options: _postOptions(),
      data: {
        'refresh': refreshToken,
      },
    );

    return AuthTokens.fromJson(_asJsonMap(response.data));
  }

  Future<void> logout({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _apiClient.request<void>(
      path: '/auth/logout',
      options: Options(
        method: 'POST',
        contentType: Headers.jsonContentType,
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
        extra: const {
          'skipAuth': true,
        },
      ),
      data: {
        'refresh': refreshToken,
      },
    );
  }

  Future<OtpRequestResponse> requestPasswordReset({
    required String email,
  }) async {
    final response = await _apiClient.request<dynamic>(
      path: '/auth/password/reset/request',
      options: _postOptions(),
      data: {
        'email': email,
      },
    );

    return OtpRequestResponse.fromJson(_asJsonMap(response.data));
  }

  Future<PasswordResetResponse> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final response = await _apiClient.request<dynamic>(
      path: '/auth/password/reset/confirm',
      options: _postOptions(),
      data: {
        'email': email,
        'code': code,
        'new_password': newPassword,
      },
    );

    return PasswordResetResponse.fromJson(_asJsonMap(response.data));
  }

  Options _postOptions() {
    return Options(
      method: 'POST',
      contentType: Headers.jsonContentType,
      extra: const {
        'skipAuth': true,
      },
    );
  }

  Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw const FormatException(
      'The server returned an invalid response format.',
    );
  }

  Future<UserModel> getCurrentUser({
    required String accessToken,
  }) async {
    final response = await _apiClient.request<dynamic>(
      path: '/users/me',
      options: Options(
        method: 'GET',
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
        extra: const {
          'skipAuth': true,
        },
      ),
    );

    return UserModel.fromJson(_asJsonMap(response.data));
  }
}
