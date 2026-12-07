import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'track_remote_data_source_provider.dart';
import 'track_repository.dart';

final trackRepositoryProvider = Provider<TrackRepository>((ref) {
  final remoteDataSource = ref.watch(trackRemoteDataSourceProvider);

  return TrackRepository(remoteDataSource);
});
