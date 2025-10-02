import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:minimuse_frontend/models/track.dart';
import 'package:palette_generator_master/palette_generator_master.dart';
import 'package:provider/provider.dart';

import '../models/playlist.dart';
import '../providers/audio_provider.dart';
import '../theme/constants.dart';
import '../widgets/playlist_thumbnail.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final Playlist playlist;
  final VoidCallback onBack;

  const PlaylistDetailScreen({super.key, required this.playlist, required this.onBack});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  Color _dominantColor = kDarkGrey;

  @override
  void initState() {
    super.initState();
    _updateDominantColor();
  }

  Future<void> _updateDominantColor() async {
    final firstTrackWithImage = widget.playlist.tracks.firstWhere(
      (t) => t.thumbnailUrl != null && t.thumbnailUrl!.isNotEmpty,
      orElse: () => Track(id: -1, creatorId: -1, title: '', audioUrl: ''),
    );

    if (firstTrackWithImage.id == -1) return;

    final provider = CachedNetworkImageProvider(firstTrackWithImage.thumbnailUrl!);
    final palette = await PaletteGeneratorMaster.fromImageProvider(provider);
    if (palette.dominantColor != null && mounted) {
      setState(() {
        _dominantColor = palette.dominantColor!.color;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return Material(
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_dominantColor.withOpacity(0.5), kBlack],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.5],
                ),
              ),
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: isTablet ? 350 : 300 * fontScale,
                    pinned: true,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        size: 24 * fontScale,
                      ),
                      onPressed: widget.onBack,
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Padding(
                        padding: EdgeInsets.all(32 * paddingScale),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            PlaylistThumbnail(
                              playlist: widget.playlist,
                              size: isTablet ? 200 : 180 * fontScale,
                            ),
                            SizedBox(height: 16 * paddingScale),
                            Text(
                              widget.playlist.name,
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.bold,
                                fontSize: 20 * fontScale,
                                color: kWhite,
                                shadows: [Shadow(blurRadius: 4 * fontScale, color: Colors.black54)],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final track = widget.playlist.tracks[index];
                        return ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16 * paddingScale,
                            vertical: 8 * paddingScale,
                          ),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(4 * fontScale),
                            child: CachedNetworkImage(
                              imageUrl: track.thumbnailUrl ?? '',
                              width: isTablet ? 60 : 50 * fontScale,
                              height: isTablet ? 60 : 50 * fontScale,
                              fit: BoxFit.cover,
                              errorWidget: (c, u, e) => Container(
                                color: kLightGrey,
                                child: Icon(
                                  Icons.music_note,
                                  size: 24 * fontScale,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            track.title,
                            style: GoogleFonts.montserrat(
                              color: kWhite,
                              fontWeight: FontWeight.w600,
                              fontSize: 16 * fontScale,
                            ),
                          ),
                          subtitle: Text(
                            track.creatorName ?? 'Unknown',
                            style: GoogleFonts.montserrat(
                              color: kGrey,
                              fontSize: 14 * fontScale,
                            ),
                          ),
                          onTap: () {
                            Provider.of<AudioProvider>(context, listen: false)
                                .playPlaylist(widget.playlist.tracks, index, track.creatorName ?? 'Unknown');
                          },
                        );
                      },
                      childCount: widget.playlist.tracks.length,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}