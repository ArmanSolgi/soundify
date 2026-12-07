final class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.coverUrl,
    required this.duration,
    required this.streamUrl,
    required this.isFavorite,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String coverUrl;
  final int duration;
  final String streamUrl;
  final bool isFavorite;

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      album: json['album'] as String,
      coverUrl: json['cover_url'] as String,
      duration: json['duration'] as int,
      streamUrl: json['stream_url'] as String,
      isFavorite: json['is_favorite'] as bool,
    );
  }
}
