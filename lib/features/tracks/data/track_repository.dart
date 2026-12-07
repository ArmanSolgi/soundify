import 'models/paginated_tracks.dart';
import 'track_remote_data_source.dart';

final class TrackRepository {
  const TrackRepository(this._remoteDataSource);

  final TrackRemoteDataSource _remoteDataSource;

  Future<PaginatedTracks> getFeaturedTracks({
    int page = 1,
    int pageSize = 20,
  }) {
    return _remoteDataSource.getFeaturedTracks(
      page: page,
      pageSize: pageSize,
    );
  }
}

