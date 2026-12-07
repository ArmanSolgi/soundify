import 'package:dio/dio.dart';

import '../security/token_store.dart';
import '../../features/auth/data/models/auth_tokens.dart';

final class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this._dio,
    this._refreshDio,
    this._tokenStorage,
  );

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStore _tokenStorage;

  static const String skipAuthKey = 'skipAuth';
  static const String _retryKey = 'authRetryAfterRefresh';

  Future<AuthTokens?>? _refreshing;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] == true) {
      handler.next(options);
      return;
    }

    try {
      final token = await _tokenStorage.readAccessToken();

      if (token != null &&
          token.isNotEmpty &&
          options.headers['Authorization'] == null) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
        ),
      );
    }
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;

    if (err.response?.statusCode != 401 ||
        requestOptions.extra[skipAuthKey] == true ||
        requestOptions.extra[_retryKey] == true ||
        requestOptions.path.endsWith('auth/token/refresh') ||
        requestOptions.headers['Authorization'] == null) {
      handler.next(err);
      return;
    }

    AuthTokens? tokens;

    try {
      final currentAccessToken =
          await _tokenStorage.readAccessToken();

      final failedAuthorization =
          requestOptions.headers['Authorization']?.toString();

      if (currentAccessToken != null &&
          currentAccessToken.isNotEmpty &&
          failedAuthorization != 'Bearer $currentAccessToken') {
        await _retryRequest(
          requestOptions,
          currentAccessToken,
          handler,
        );
        return;
      }

      tokens = await _refreshTokens();
    } on DioException catch (refreshError) {
      final statusCode = refreshError.response?.statusCode;

      if (statusCode == 401 || statusCode == 403) {
        await _tokenStorage.clearTokens();
      }

      handler.next(err);
      return;
    } catch (_) {
      handler.next(err);
      return;
    }

    if (tokens == null) {
      handler.next(err);
      return;
    }

    await _retryRequest(
      requestOptions,
      tokens.access,
      handler,
    );
  }

  Future<void> _retryRequest(
    RequestOptions requestOptions,
    String accessToken,
    ErrorInterceptorHandler handler,
  ) async {
    requestOptions.headers['Authorization'] =
        'Bearer $accessToken';

    requestOptions.extra[_retryKey] = true;

    try {
      final response = await _dio.fetch<dynamic>(requestOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<AuthTokens?> _refreshTokens() {
    final activeRefresh = _refreshing;

    if (activeRefresh != null) {
      return activeRefresh;
    }

    final operation = _performRefresh();
    _refreshing = operation;

    return operation.whenComplete(() {
      if (identical(_refreshing, operation)) {
        _refreshing = null;
      }
    });
  }

  Future<AuthTokens?> _performRefresh() async {
    final refreshToken = await _tokenStorage.readRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      await _tokenStorage.clearTokens();
      return null;
    }

    final response = await _refreshDio.post<dynamic>(
      'auth/token/refresh',
      data: {
        'refresh': refreshToken,
      },
      options: Options(
        contentType: Headers.jsonContentType,
      ),
    );

    if (response.data is! Map) {
      throw const FormatException(
        'The server returned an invalid token response.',
      );
    }

    final tokens = AuthTokens.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );

    if (tokens.access.isEmpty || tokens.refresh.isEmpty) {
      throw const FormatException(
        'The server returned empty authentication tokens.',
      );
    }

    await _tokenStorage.saveTokens(
      accessToken: tokens.access,
      refreshToken: tokens.refresh,
    );

    return tokens;
  }
}
