import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:minimuse_frontend/theme/constants.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/audio_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FullPlayerScreen extends StatelessWidget {
  const FullPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;

    return Consumer<AudioProvider>(
      builder: (context, audioProvider, child) {
        final track = audioProvider.currentTrack;

        if (track == null) {
          return Scaffold(
            body: Center(
              child: Text(
                'No track playing',
                style: GoogleFonts.montserrat(
                  fontSize: 16 * fontScale,
                  color: Colors.white70,
                ),
              ),
            ),
          );
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.keyboard_arrow_down,
                size: 28 * fontScale,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Now Playing',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w600,
                fontSize: 14 * fontScale,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(
                  Icons.playlist_add,
                  size: 24 * fontScale,
                ),
                onPressed: () {
                  final audioProvider = Provider.of<AudioProvider>(context, listen: false);
                  if (audioProvider.currentTrack != null) {
                    audioProvider.showAddToPlaylist(context, audioProvider.currentTrack!);
                  }
                },
                tooltip: 'Add to Playlist',
              ),
            ],
          ),
          body: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(
                      track.thumbnailUrl ?? '',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20.0 * fontScale, sigmaY: 20.0 * fontScale),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.7),
                          const Color(0xFF121212).withOpacity(0.8),
                          const Color(0xFF121212),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.5, 0.8],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16 * paddingScale),
                  child: Column(
                    children: [
                      const Spacer(),
                      Hero(
                        tag: 'track-art-${track.id}',
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12 * fontScale),
                            child: CachedNetworkImage(
                              imageUrl: track.thumbnailUrl ?? 'https://placehold.co/400x400/121212/FFFFFF/png?text=T',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2),
                      SizedBox(height: 32 * paddingScale),
                      Text(
                        track.title,
                        style: GoogleFonts.montserrat(
                          fontSize: 20 * fontScale,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8 * paddingScale),
                      Text(
                        audioProvider.creatorName ?? 'Unknown Artist',
                        style: GoogleFonts.montserrat(
                          fontSize: 14 * fontScale,
                          color: Colors.white70,
                        ),
                      ),
                      const Spacer(),
                      _buildProgressBar(context, audioProvider, fontScale),
                      _buildControls(context, audioProvider, fontScale, paddingScale),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(BuildContext context, AudioProvider audioProvider, double fontScale) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7.0 * fontScale),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 15.0 * fontScale),
            trackHeight: 4 * fontScale,
          ),
          child: Slider(
            value: audioProvider.position.inSeconds.toDouble(),
            max: audioProvider.duration.inSeconds.toDouble().clamp(1.0, double.infinity),
            activeColor: Colors.white,
            inactiveColor: Colors.white.withOpacity(0.3),
            onChanged: (value) {
              audioProvider.seek(Duration(seconds: value.toInt()));
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatDuration(audioProvider.position),
              style: GoogleFonts.montserrat(fontSize: 12 * fontScale),
            ),
            Text(
              _formatDuration(audioProvider.duration),
              style: GoogleFonts.montserrat(fontSize: 12 * fontScale),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, AudioProvider audioProvider, double fontScale, double paddingScale) {

    const fontScale = 1.0; 
    const paddingScale = 1.0;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16 * paddingScale),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: Icon(
              Icons.shuffle,
              size: 24 * fontScale,

              color: audioProvider.isShuffleEnabled ? kGreen : Colors.white,
            ),

            onPressed: audioProvider.toggleShuffle,
          ),
          IconButton(
            icon: Icon(Icons.skip_previous_rounded, size: 36 * fontScale),
            onPressed: audioProvider.previousTrack,
          ),
          IconButton(
            icon: Icon(
              audioProvider.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
              size: 64 * fontScale,
              color: Colors.white,
            ),
            onPressed: () {
              if (audioProvider.isPlaying) {
                audioProvider.pauseTrack();
              } else {
                audioProvider.resumeTrack();
              }
            },
          ),
          IconButton(
            icon: Icon(Icons.skip_next_rounded, size: 36 * fontScale),
            onPressed: audioProvider.nextTrack,
          ),
          IconButton(

            icon: Icon(
              audioProvider.repeatMode == RepeatMode.one ? Icons.repeat_one : Icons.repeat,
              size: 24 * fontScale,

              color: audioProvider.repeatMode != RepeatMode.off ? kGreen : Colors.white,
            ),

            onPressed: audioProvider.cycleRepeatMode,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}