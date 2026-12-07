import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import 'models/paginated_tracks.dart';

final class TrackRemoteDataSource {
  const TrackRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<PaginatedTracks> getFeaturedTracks({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _apiClient.request<dynamic>(
      path: '/tracks/featured',
      options: Options(method: 'GET'),
      queryParameters: {
        'page': page,
        'page_size': pageSize,
      },
    );

    return PaginatedTracks.fromJson(_asJsonMap(response.data));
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
}

