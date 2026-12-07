import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/config/api_config.dart';
import 'package:soundify/core/network/api_client.dart';
import 'package:soundify/core/security/token_storage.dart';

final class RecordingAdapter implements HttpClientAdapter {
  final List<String> requestedUrls = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedUrls.add(options.uri.toString());

    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('API endpoints resolve correctly under the base URL', () async {
    final adapter = RecordingAdapter();

    final dio = Dio(
      BaseOptions(baseUrl: ApiConfig.baseUrl),
    );

    dio.httpClientAdapter = adapter;

    final client = ApiClient(
      dio: dio,
      refreshDio: Dio(BaseOptions(baseUrl: ApiConfig.baseUrl)),
      tokenStorage: TokenStorage(),
    );

    addTearDown(() => client.close(force: true));

    await client.request<dynamic>(
      path: '/auth/login',
      options: Options(
        method: 'POST',
        extra: const {'skipAuth': true},
      ),
    );

    await client.request<dynamic>(
      path: '/auth/token/refresh',
      options: Options(
        method: 'POST',
        extra: const {'skipAuth': true},
      ),
    );

    await client.request<dynamic>(
      path: '/users/me',
      options: Options(
        method: 'GET',
        extra: const {'skipAuth': true},
      ),
    );

    expect(adapter.requestedUrls, [
      'https://soundify.easyfound.ir/api/v1/auth/login',
      'https://soundify.easyfound.ir/api/v1/auth/token/refresh',
      'https://soundify.easyfound.ir/api/v1/users/me',
    ]);
  });
}
