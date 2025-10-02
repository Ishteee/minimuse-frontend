import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/playlist.dart';
import '../theme/constants.dart';

class PlaylistThumbnail extends StatelessWidget {
  final Playlist playlist;
  final double size;

  const PlaylistThumbnail({
    super.key,
    required this.playlist,
    this.size = 60.0,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    // Scale the size parameter based on screen size
    final scaledSize = isTablet ? size * fontScale * 1.2 : size * fontScale;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8 * fontScale),
      child: Container(
        height: scaledSize,
        width: scaledSize,
        color: kLightGrey,
        child: _buildThumbnailContent(context),
      ),
    );
  }

  Widget? _buildThumbnailContent(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;

    final tracksWithThumbnails = playlist.tracks
        .where((track) => track.thumbnailUrl != null && track.thumbnailUrl!.isNotEmpty)
        .toList();

    if (tracksWithThumbnails.isEmpty) {
      return Center(
        child: Icon(
          Icons.playlist_play,
          size: 30 * fontScale,
          color: kGrey,
        ),
      );
    }

    if (tracksWithThumbnails.length < 4) {
      return CachedNetworkImage(
        imageUrl: tracksWithThumbnails.first.thumbnailUrl!,
        fit: BoxFit.cover,
        errorWidget: (context, url, error) => Center(
          child: Icon(
            Icons.music_note,
            size: 30 * fontScale,
            color: kGrey,
          ),
        ),
      );
    } else {
      return GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
        itemCount: 4,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          return CachedNetworkImage(
            imageUrl: tracksWithThumbnails[index].thumbnailUrl!,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) => Center(
              child: Icon(
                Icons.music_note,
                size: 15 * fontScale,
                color: kGrey,
              ),
            ),
          );
        },
      );
    }
  }
}