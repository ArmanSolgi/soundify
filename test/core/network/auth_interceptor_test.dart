import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:soundify/core/errors/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/config/api_config.dart';
import 'package:soundify/core/network/api_client.dart';
import 'package:soundify/core/security/token_store.dart';

final class FakeTokenStore implements TokenStore {
  FakeTokenStore({
    this.accessToken = 'old-access',
    this.refreshToken = 'old-refresh',
  });

  String? accessToken;
  String? refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<bool> hasTokens() async =>
      accessToken != null &&
      accessToken!.isNotEmpty &&
      refreshToken != null &&
      refreshToken!.isNotEmpty;

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

final class CallbackAdapter implements HttpClientAdapter {
  CallbackAdapter(this.onRequest);

  final ResponseBody Function(RequestOptions options) onRequest;
  final List<String?> authorizationHeaders = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    authorizationHeaders.add(
      options.headers['Authorization'] as String?,
    );

    return onRequest(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(
  Map<String, dynamic> data, {
  required int statusCode,
}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  test(
    'Expired access token is refreshed and the original request is retried',
    () async {
      final tokenStore = FakeTokenStore();

      final apiAdapter = CallbackAdapter((options) {
        final authorization = options.headers['Authorization'];

        if (authorization == 'Bearer new-access') {
          return jsonResponse({
            'id': 1,
            'username': 'student01',
          }, statusCode: 200);
        }

        return jsonResponse({
          'error': {
            'code': 'token_expired',
            'message': 'Access token expired.',
            'details': {},
          },
        }, statusCode: 401);
      });

      final refreshAdapter = CallbackAdapter((options) {
        return jsonResponse({
          'access': 'new-access',
          'refresh': 'new-refresh',
        }, statusCode: 200);
      });

      final dio = Dio(
        BaseOptions(baseUrl: ApiConfig.baseUrl),
      )..httpClientAdapter = apiAdapter;

      final refreshDio = Dio(
        BaseOptions(baseUrl: ApiConfig.baseUrl),
      )..httpClientAdapter = refreshAdapter;

      final client = ApiClient(
        dio: dio,
        refreshDio: refreshDio,
        tokenStorage: tokenStore,
      );

      addTearDown(() => client.close(force: true));

      final response = await client.request<Map<String, dynamic>>(
        path: '/users/me',
        options: Options(method: 'GET'),
      );

      expect(response.statusCode, 200);
      expect(response.data?['id'], 1);

      expect(apiAdapter.authorizationHeaders, [
        'Bearer old-access',
        'Bearer new-access',
      ]);

      expect(refreshAdapter.authorizationHeaders.length, 1);

      expect(tokenStore.accessToken, 'new-access');
      expect(tokenStore.refreshToken, 'new-refresh');
    },
  );

  test(
    'Concurrent requests share a single refresh operation',
    () async {
      final tokenStore = FakeTokenStore();

      final apiAdapter = CallbackAdapter((options) {
        if (options.headers['Authorization'] == 'Bearer new-access') {
          return jsonResponse({
            'id': 1,
            'username': 'student01',
          }, statusCode: 200);
        }

        return jsonResponse({
          'error': {
            'code': 'token_expired',
            'message': 'Access token expired.',
            'details': {},
          },
        }, statusCode: 401);
      });

      final refreshAdapter = CallbackAdapter((options) {
        return jsonResponse({
          'access': 'new-access',
          'refresh': 'new-refresh',
        }, statusCode: 200);
      });

      final dio = Dio(
        BaseOptions(baseUrl: ApiConfig.baseUrl),
      )..httpClientAdapter = apiAdapter;

      final refreshDio = Dio(
        BaseOptions(baseUrl: ApiConfig.baseUrl),
      )..httpClientAdapter = refreshAdapter;

      final client = ApiClient(
        dio: dio,
        refreshDio: refreshDio,
        tokenStorage: tokenStore,
      );

      addTearDown(() => client.close(force: true));

      final responses = await Future.wait([
        client.request<Map<String, dynamic>>(
          path: '/users/me',
          options: Options(method: 'GET'),
        ),
        client.request<Map<String, dynamic>>(
          path: '/users/me',
          options: Options(method: 'GET'),
        ),
      ]);

      expect(responses, hasLength(2));
      expect(responses.every((response) => response.statusCode == 200), true);

      expect(
        apiAdapter.authorizationHeaders
            .where((value) => value == 'Bearer old-access'),
        hasLength(2),
      );

      expect(
        apiAdapter.authorizationHeaders
            .where((value) => value == 'Bearer new-access'),
        hasLength(2),
      );

      expect(refreshAdapter.authorizationHeaders, hasLength(1));

      expect(tokenStore.accessToken, 'new-access');
      expect(tokenStore.refreshToken, 'new-refresh');
    },
  );

  test(
    'Rejected refresh token clears stored tokens',
    () async {
      final tokenStore = FakeTokenStore();

      final apiAdapter = CallbackAdapter((options) {
        return jsonResponse({
          'error': {
            'code': 'token_expired',
            'message': 'Access token expired.',
            'details': {},
          },
        }, statusCode: 401);
      });

      final refreshAdapter = CallbackAdapter((options) {
        return jsonResponse({
          'error': {
            'code': 'invalid_refresh_token',
            'message': 'Refresh token is invalid or expired.',
            'details': {},
          },
        }, statusCode: 401);
      });

      final dio = Dio(
        BaseOptions(baseUrl: ApiConfig.baseUrl),
      )..httpClientAdapter = apiAdapter;

      final refreshDio = Dio(
        BaseOptions(baseUrl: ApiConfig.baseUrl),
      )..httpClientAdapter = refreshAdapter;

      final client = ApiClient(
        dio: dio,
        refreshDio: refreshDio,
        tokenStorage: tokenStore,
      );

      addTearDown(() => client.close(force: true));

      await expectLater(
        client.request<dynamic>(
          path: '/users/me',
          options: Options(method: 'GET'),
        ),
        throwsA(isA<ApiException>()),
      );

      expect(refreshAdapter.authorizationHeaders, hasLength(1));
      expect(tokenStore.accessToken, isNull);
      expect(tokenStore.refreshToken, isNull);
    },
  );
}
