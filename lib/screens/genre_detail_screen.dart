import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/audio_provider.dart';
import '../providers/creator_provider.dart';
import '../theme/constants.dart';
import '../widgets/mini_player.dart';

class GenreDetailScreen extends StatelessWidget {
  final String genre;
  final Color color;
  final String imageUrl;

  const GenreDetailScreen({
    super.key,
    required this.genre,
    required this.color,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    final allTracks = Provider.of<CreatorProvider>(context, listen: false)
        .creators
        .expand((c) => (c['tracks'] as List? ?? []).map((t) => Track.fromJson({...t, 'creator_name': c['name']})))
        .toList();
    final genreTracks = allTracks.where((track) => track.genre == genre).toList();

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: isTablet ? 250 : 200 * fontScale,
                  pinned: true,
                  stretch: true,
                  backgroundColor: color,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      genre,
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        fontSize: 24 * fontScale,
                        color: kWhite,
                      ),
                    ),
                    centerTitle: true,
                    background: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, color.withOpacity(0.8), kBlack],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final track = genreTracks[index];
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
                            fontWeight: FontWeight.w600,
                            fontSize: 16 * fontScale,
                            color: kWhite,
                          ),
                        ),
                        subtitle: Text(
                          track.creatorName ?? 'Unknown',
                          style: GoogleFonts.montserrat(
                            fontSize: 14 * fontScale,
                            color: kGrey,
                          ),
                        ),
                        onTap: () {
                          Provider.of<AudioProvider>(context, listen: false).playTrack(track, queue: genreTracks);
                        },
                      );
                    },
                    childCount: genreTracks.length,
                  ),
                ),
              ],
            ),
          ),
          const MiniPlayer(),
        ],
      ),
    );
  }
}