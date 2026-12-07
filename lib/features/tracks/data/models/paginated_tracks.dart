import 'track.dart';

final class PaginatedTracks {
  const PaginatedTracks({
    required this.count,
    required this.next,
    required this.previous,
    required this.results,
  });

  final int count;
  final String? next;
  final String? previous;
  final List<Track> results;

  factory PaginatedTracks.fromJson(Map<String, dynamic> json) {
    return PaginatedTracks(
      count: json['count'] as int,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>)
          .map(
            (item) => Track.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}
