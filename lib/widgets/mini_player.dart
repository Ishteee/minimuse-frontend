import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/audio_provider.dart';
import '../screens/full_player_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return Consumer<AudioProvider>(
      builder: (context, audioProvider, child) {
        final track = audioProvider.currentTrack;
        if (track == null) return const SizedBox.shrink();

        final progress = (audioProvider.position.inMilliseconds /
                (audioProvider.duration.inMilliseconds.clamp(1, double.infinity)))
            .clamp(0.0, 1.0);

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => const FullPlayerScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            );
          },
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: 8 * paddingScale,
              vertical: 4 * paddingScale,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(8 * fontScale),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: 'track-art-${track.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8 * fontScale),
                          bottomLeft: Radius.circular(8 * fontScale),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: track.thumbnailUrl ?? 'https://placehold.co/60x60/121212/FFFFFF/png?text=T',
                          width: isTablet ? 80 * fontScale : 60 * fontScale,
                          height: isTablet ? 80 * fontScale : 60 * fontScale,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Icon(
                            Icons.music_note,
                            size: 40 * fontScale,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12 * paddingScale),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            track.title,
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontSize: 16 * fontScale,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            audioProvider.creatorName ?? 'Unknown',
                            style: GoogleFonts.montserrat(
                              color: Colors.white54,
                              fontSize: 14 * fontScale,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        audioProvider.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 36 * fontScale,
                      ),
                      onPressed: () {
                        if (audioProvider.isPlaying) {
                          audioProvider.pauseTrack();
                        } else {
                          audioProvider.playTrack(track, creatorName: audioProvider.creatorName);
                        }
                      },
                    ),
                    SizedBox(width: 8 * paddingScale),
                  ],
                ),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade700,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 2.5 * fontScale,
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms),
        );
      },
    );
  }
}