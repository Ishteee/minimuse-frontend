import 'package:flutter/material.dart';
import 'package:minimuse_frontend/widgets/discovery_card.dart';
import 'package:minimuse_frontend/widgets/quick_pick_card.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/playlist.dart';
import '../models/track.dart';
import '../providers/creator_provider.dart';
import '../providers/audio_provider.dart';
import '../providers/user_provider.dart';
import '../theme/constants.dart';
import '../widgets/creator_avatar.dart';
import '../widgets/playlist_card.dart';

class ListenerFeedScreen extends StatefulWidget {
  final VoidCallback onSearchSelected;
  final VoidCallback onAccountSelected;
  final void Function(Playlist playlist) onPlaylistSelected;
  final void Function(Map<String, dynamic> creator) onCreatorSelected;
  const ListenerFeedScreen({
    super.key,
    required this.onSearchSelected,
    required this.onAccountSelected,
    required this.onPlaylistSelected,
    required this.onCreatorSelected,
  });

  @override
  _ListenerFeedScreenState createState() => _ListenerFeedScreenState();
}

class _ListenerFeedScreenState extends State<ListenerFeedScreen> {
  int _selectedViewIndex = 0;
  final List<String> _views = ['Home', 'Discover'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      Provider.of<CreatorProvider>(context, listen: false).fetchCreators(user?.id);
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good Morning';
    }
    if (hour >= 12 && hour < 18) {
      return 'Good Afternoon';
    }
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;

    return Material(
      color: kBlack,
      child: Consumer<CreatorProvider>(
        builder: (context, creatorProvider, child) {
          if (creatorProvider.isLoading) {
            return Center(child: CircularProgressIndicator(color: kGreen));
          }
          if (creatorProvider.error != null) {
            return Center(
              child: Text(
                creatorProvider.error!,
                style: GoogleFonts.montserrat(
                  fontSize: 16 * fontScale,
                  color: kWhite,
                ),
              ),
            );
          }

          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  pinned: true,
                  floating: true,
                  snap: true,
                  backgroundColor: innerBoxIsScrolled ? kDarkGrey : kBlack,
                  title: Text(
                    _getGreeting(),
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 24 * fontScale,
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: EdgeInsets.only(
                        right: 16 * paddingScale,
                        left: 8 * paddingScale,
                      ),
                      child: GestureDetector(
                        onTap: widget.onAccountSelected,
                        child: CircleAvatar(
                          radius: isTablet ? 20 : 16 * fontScale,
                          backgroundColor: kLightGrey,
                          backgroundImage: CachedNetworkImageProvider(
                            'https://placehold.co/100x100/1DB954/FFFFFF/png?text=${user?.name[0] ?? 'U'}',
                          ),
                        ),
                      ),
                    ),
                  ],
                  bottom: PreferredSize(
                    preferredSize: Size.fromHeight(50 * fontScale),
                    child: Container(
                      height: 50 * fontScale,
                      alignment: Alignment.centerLeft,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 16 * paddingScale),
                        itemCount: _views.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(right: 8 * paddingScale),
                            child: ChoiceChip(
                              label: Text(
                                _views[index],
                                style: GoogleFonts.montserrat(
                                  color: _selectedViewIndex == index ? kBlack : kWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14 * fontScale,
                                ),
                              ),
                              selected: _selectedViewIndex == index,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedViewIndex = selected ? index : _selectedViewIndex;
                                });
                              },
                              backgroundColor: kLightGrey,
                              selectedColor: kGreen,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16 * paddingScale,
                                vertical: 8 * paddingScale,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20 * fontScale),
                                side: BorderSide.none,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ];
            },
            body: _selectedViewIndex == 0
                ? _buildHomeView(creatorProvider.creators, screenWidth, fontScale, paddingScale, isTablet)
                : _buildDiscoveryView(creatorProvider.creators, screenWidth, fontScale, paddingScale, isTablet),
          );
        },
      ),
    );
  }

  Widget _buildHomeView(
    List<Map<String, dynamic>> creators,
    double screenWidth,
    double fontScale,
    double paddingScale,
    bool isTablet,
  ) {
    return ValueListenableBuilder<Box<Playlist>>(
      valueListenable: Hive.box<Playlist>('playlistBox').listenable(),
      builder: (context, playlistBox, _) {
        final playlists = playlistBox.values.where((p) => p.tracks.isNotEmpty).toList();

        return ValueListenableBuilder<Box<Track>>(
          valueListenable: Hive.box<Track>('historyBox').listenable(),
          builder: (context, historyBox, _) {
            final history = historyBox.values.toList().reversed.toList();
            final quickPicks = [...playlists, ...history];
            quickPicks.shuffle();

            return CustomScrollView(
              slivers: [
                _buildQuickPicksGrid(quickPicks.take(6).toList(), screenWidth, fontScale, paddingScale, isTablet),
                if (history.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: _buildSectionHeader('Recently Played', fontScale, paddingScale),
                  ),
                  _buildRecentlyPlayedSection(history, screenWidth, fontScale, paddingScale, isTablet),
                ],
                SliverToBoxAdapter(
                  child: _buildSectionHeader('Featured Creators', fontScale, paddingScale),
                ),
                _buildCreatorsSection(creators, screenWidth, fontScale, paddingScale, isTablet),
                SliverToBoxAdapter(
                  child: _buildSectionHeader('New Tracks', fontScale, paddingScale),
                ),
                _buildTracksSection(creators, screenWidth, fontScale, paddingScale),
                SliverToBoxAdapter(child: SizedBox(height: 32 * paddingScale)),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildQuickPicksGrid(
    List<dynamic> items,
    double screenWidth,
    double fontScale,
    double paddingScale,
    bool isTablet,
  ) {
    if (items.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    final crossAxisCount = isTablet ? 3 : 2;

    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: 16 * paddingScale,
        vertical: 20 * paddingScale,
      ),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12 * paddingScale,
          mainAxisSpacing: 12 * paddingScale,
          childAspectRatio: isTablet ? 3.5 : 3,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = items[index];
            String title = '';
            String imageUrl = '';
            VoidCallback onTap = () {};

            if (item is Playlist) {
              title = item.name;
              imageUrl = item.tracks.isNotEmpty ? item.tracks.first.thumbnailUrl ?? '' : '';
              onTap = () => widget.onPlaylistSelected(item);
            } else if (item is Track) {
              title = item.title;
              imageUrl = item.thumbnailUrl ?? '';
              onTap = () => Provider.of<AudioProvider>(context, listen: false).playTrack(item);
            }

            return QuickPickCard(imageUrl: imageUrl, title: title, onTap: onTap)
                .animate()
                .fadeIn(delay: (100 * index).ms)
                .moveX(begin: -20 * fontScale);
          },
          childCount: items.length,
        ),
      ),
    );
  }

  Widget _buildDiscoveryView(
    List<Map<String, dynamic>> creators,
    double screenWidth,
    double fontScale,
    double paddingScale,
    bool isTablet,
  ) {
    final allTracks = creators
        .expand((c) => (c['tracks'] as List? ?? []).map((t) => Track.fromJson({...t, 'creator_name': c['name']})))
        .toList();
    allTracks.shuffle();

    final crossAxisCount = isTablet ? 4 : 2;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(16 * paddingScale),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 16 * paddingScale,
              mainAxisSpacing: 16 * paddingScale,
              childAspectRatio: isTablet ? 0.9 : 0.8,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final track = allTracks[index];
                return DiscoveryCard(
                  track: track,
                  onTap: () => Provider.of<AudioProvider>(context, listen: false).playTrack(track, queue: allTracks),
                ).animate().fadeIn(delay: (50 * (index % 10)).ms);
              },
              childCount: allTracks.length,
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildSectionHeader(String title, double fontScale, double paddingScale) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16 * paddingScale,
        right: 16 * paddingScale,
        top: 6 * paddingScale,
        bottom: 16 * paddingScale,
      ),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 22 * fontScale,
          fontWeight: FontWeight.bold,
          color: kWhite,
        ),
      ).animate().fadeIn(duration: 400.ms),
    );
  }

  SliverToBoxAdapter _buildRecentlyPlayedSection(
    List<Track> history,
    double screenWidth,
    double fontScale,
    double paddingScale,
    bool isTablet,
  ) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: isTablet ? 260 : 220 * fontScale,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16 * paddingScale),
          itemCount: history.length,
          itemBuilder: (context, index) {
            final track = history[index];
            return PlaylistCard(
              playlist: Playlist(id: track.id.toString(), name: track.title, tracks: [track]),
              onTap: () {
                Provider.of<AudioProvider>(context, listen: false).playTrack(track, queue: history);
              },
            ).animate().fadeIn(delay: (100 * index).ms, duration: 500.ms).slideX(begin: 0.2);
          },
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildCreatorsSection(
    List<Map<String, dynamic>> creators,
    double screenWidth,
    double fontScale,
    double paddingScale,
    bool isTablet,
  ) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: isTablet ? 240 : 200 * fontScale,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16 * paddingScale),
          itemCount: creators.length,
          itemBuilder: (context, index) {
            final creator = creators[index];
            return CreatorAvatar(
              creator: creator,
              onTap: () {
                widget.onCreatorSelected(creator);
              },
            ).animate().fadeIn(delay: (100 * index).ms, duration: 500.ms).slideX(begin: 0.2, curve: Curves.easeOut);
          },
        ),
      ),
    );
  }

  SliverList _buildTracksSection(
    List<Map<String, dynamic>> creators,
    double screenWidth,
    double fontScale,
    double paddingScale,
  ) {
    final allTracks = creators
        .expand((c) => (c['tracks'] as List? ?? []).map((t) => Track.fromJson({...t, 'creator_name': c['name']})))
        .toList();
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final track = allTracks[index];
          return ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16 * paddingScale,
              vertical: 4 * paddingScale,
            ),
            leading: AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4 * fontScale),
                child: CachedNetworkImage(
                  imageUrl: track.thumbnailUrl ?? 'https://placehold.co/64x64/1DB954/FFFFFF/png?text=T',
                  fit: BoxFit.cover,
                  width: 48 * fontScale,
                  height: 48 * fontScale,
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
            onTap: () => Provider.of<AudioProvider>(context, listen: false).playTrack(track, queue: allTracks),
          ).animate().fadeIn(delay: (50 * index).ms, duration: 400.ms).slideY(begin: 0.2, curve: Curves.easeOut);
        },
        childCount: allTracks.length,
      ),
    );
  }
}