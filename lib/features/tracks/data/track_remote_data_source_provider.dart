import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_provider.dart';
import 'track_remote_data_source.dart';

final trackRemoteDataSourceProvider =
    Provider<TrackRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);

  return TrackRemoteDataSource(apiClient);
});
