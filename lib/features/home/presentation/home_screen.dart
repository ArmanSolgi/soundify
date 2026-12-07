import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../tracks/presentation/featured_tracks_provider.dart';

final class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featuredTracks = ref.watch(featuredTracksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Soundify'),
        centerTitle: false,
      ),
      body: featuredTracks.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unable to load featured tracks.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(featuredTracksProvider);
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (response) {
          if (response.results.isEmpty) {
            return const Center(
              child: Text('No featured tracks available.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: response.results.length,
            itemBuilder: (context, index) {
              final track = response.results[index];

              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    track.coverUrl,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        width: 52,
                        height: 52,
                        child: Icon(Icons.music_note),
                      );
                    },
                  ),
                ),
                title: Text(track.title),
                subtitle: Text(track.artist),
              );
            },
          );
        },
      ),
    );
  }
}

