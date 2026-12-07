import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/track_repository_provider.dart';
import '../data/models/paginated_tracks.dart';

final featuredTracksProvider =
    FutureProvider<PaginatedTracks>((ref) {
  final repository = ref.watch(trackRepositoryProvider);

  return repository.getFeaturedTracks();
});

