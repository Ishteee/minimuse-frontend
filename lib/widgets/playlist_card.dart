import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/playlist.dart';
import '../theme/constants.dart';

class PlaylistCard extends StatefulWidget {
  final Playlist playlist;
  final VoidCallback? onTap;

  const PlaylistCard({super.key, required this.playlist, this.onTap});

  @override
  State<PlaylistCard> createState() => _PlaylistCardState();
}

class _PlaylistCardState extends State<PlaylistCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        if (widget.onTap != null) {
          widget.onTap!();
        }
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          width: isTablet ? 200 * fontScale : 160 * fontScale,
          margin: EdgeInsets.only(right: 16 * paddingScale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPlaylistThumbnail(fontScale),
              SizedBox(height: 12 * paddingScale),
              Text(
                widget.playlist.name,
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600,
                  color: kWhite,
                  fontSize: 14 * fontScale,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaylistThumbnail(double fontScale) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8 * fontScale),
      child: Container(
        height: 160 * fontScale,
        width: 160 * fontScale,
        color: kLightGrey,
        child: _buildThumbnailContent(),
      ),
    );
  }

  Widget? _buildThumbnailContent() {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;

    final tracksWithThumbnails = widget.playlist.tracks
        .where((track) => track.thumbnailUrl != null && track.thumbnailUrl!.isNotEmpty)
        .toList();

    if (tracksWithThumbnails.isEmpty) {
      return Center(
        child: Icon(
          Icons.music_note,
          size: 70 * fontScale,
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
            size: 70 * fontScale,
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
                size: 35 * fontScale, // Smaller icon for grid
                color: kGrey,
              ),
            ),
          );
        },
      );
    }
  }
}