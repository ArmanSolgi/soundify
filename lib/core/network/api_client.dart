import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../errors/api_exception.dart';
import '../security/token_store.dart';
import 'auth_interceptor.dart';

final class ApiClient {
  ApiClient({
    Dio? dio,
    Dio? refreshDio,
    required TokenStore tokenStorage,
  })  : dio = dio ?? _createDio(),
        _refreshDio = refreshDio ?? _createDio() {
    this.dio.interceptors.add(
      AuthInterceptor(
        this.dio,
        _refreshDio,
        tokenStorage,
      ),
    );
  }

  final Dio dio;
  final Dio _refreshDio;

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {
          'Accept': 'application/json',
        },
      ),
    );
  }

  void close({bool force = false}) {
    dio.close(force: force);
    _refreshDio.close(force: force);
  }

  Future<Response<T>> request<T>({
    required String path,
    required Options options,
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final requestPath = path.startsWith('/')
          ? path.substring(1)
          : path;

      return await dio.request<T>(
        requestPath,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (exception) {
      throw ApiException.fromDio(exception);
    }
  }
}
