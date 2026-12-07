abstract final class ApiConfig {
  static const String baseUrl =
      'https://soundify.easyfound.ir/api/v1/';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
