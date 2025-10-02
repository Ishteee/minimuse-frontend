import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/track.dart';
import '../providers/audio_provider.dart';
import 'package:provider/provider.dart';

class TrackCard extends StatelessWidget {
  final Track? track;
  final String creatorName;
  final bool isSubscribed;
  final VoidCallback? onSubscribe;
  final VoidCallback? onTap;
  final bool showAddToPlaylist;

  const TrackCard({
    super.key,
    this.track,
    required this.creatorName,
    required this.isSubscribed,
    this.onSubscribe,
    this.onTap,
    this.showAddToPlaylist = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return GestureDetector(
      onTap: track != null ? onTap : null,
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: 4 * paddingScale,
          vertical: 4 * paddingScale,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 8 * paddingScale,
          vertical: 8 * paddingScale,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(8 * fontScale),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4 * fontScale,
              offset: Offset(0, 2 * fontScale),
            ),
          ],
        ),
        child: Row(
          children: [
            track?.thumbnailUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8 * fontScale),
                    child: CachedNetworkImage(
                      imageUrl: track!.thumbnailUrl!,
                      width: isTablet ? 80 * fontScale : 60 * fontScale,
                      height: isTablet ? 80 * fontScale : 60 * fontScale,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => CircularProgressIndicator(
                        color: const Color(0xFF1DB954),
                        strokeWidth: 2 * fontScale,
                      ),
                      errorWidget: (context, url, error) {
                        debugPrint('Thumbnail error: $error for URL: $url');
                        return Icon(
                          Icons.music_note,
                          size: 40 * fontScale,
                          color: Colors.white70,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.music_note,
                    size: 40 * fontScale,
                    color: Colors.white70,
                  ),
            SizedBox(width: 12 * paddingScale),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track?.title ?? 'No track available',
                    style: GoogleFonts.montserrat(
                      fontSize: 16 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: track != null ? Colors.white : Colors.white54,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    creatorName,
                    style: GoogleFonts.montserrat(
                      fontSize: 12 * fontScale,
                      color: Colors.white54,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (track != null && showAddToPlaylist)
              IconButton(
                icon: Icon(
                  Icons.playlist_add,
                  color: const Color(0xFF1DB954),
                  size: 28 * fontScale,
                ),
                onPressed: () => Provider.of<AudioProvider>(context, listen: false).showAddToPlaylist(context, track!),
              ).animate().scale(duration: 400.ms, delay: 100.ms),
            IconButton(
              icon: Icon(
                isSubscribed ? Icons.star : Icons.star_border,
                color: isSubscribed ? const Color(0xFF1DB954) : Colors.white70,
                size: 28 * fontScale,
              ),
              onPressed: onSubscribe,
            ).animate().scale(duration: 400.ms),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).scaleY(begin: 0.8, end: 1.0),
    );
  }
}