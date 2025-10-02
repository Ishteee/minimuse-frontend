import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:minimuse_frontend/models/playlist.dart';
import 'package:minimuse_frontend/screens/genre_detail_screen.dart';
import 'package:minimuse_frontend/widgets/playlist_card.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/track.dart';
import '../providers/creator_provider.dart';
import '../providers/audio_provider.dart';
import '../theme/constants.dart';

class SearchScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> creator) onCreatorSelected;
  const SearchScreen({super.key, required this.onCreatorSelected});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<Map<String, dynamic>> _filteredCreators = [];
  List<Track> _filteredTracks = [];

  final Map<String, Color> genreColors = {
    'Rap': Colors.red.shade800,
    'Pop': Colors.blue.shade700,
    'EDM': Colors.purple.shade700,
    'Rock': Colors.orange.shade900,
    'Chill': Colors.teal.shade700,
    'Evergreen': Colors.green.shade800,
  };

  void _runFilter(String enteredKeyword) {
    final allCreators = Provider.of<CreatorProvider>(context, listen: false).creators;
    List<Map<String, dynamic>> creatorResults = [];
    List<Track> trackResults = [];

    if (enteredKeyword.isEmpty) {
      creatorResults = [];
      trackResults = [];
    } else {
      creatorResults = allCreators
          .where((creator) =>
              creator['name'].toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();

      trackResults = allCreators
          .expand((creator) => (creator['tracks'] as List<dynamic>? ?? [])
              .map((track) => Track.fromJson({...track, 'creator_name': creator['name']}))
              .where((track) =>
                  track.title.toLowerCase().contains(enteredKeyword.toLowerCase())))
          .toList();
    }

    setState(() {
      _filteredCreators = creatorResults;
      _filteredTracks = trackResults;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Search',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 24 * fontScale,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16 * paddingScale),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: _runFilter,
                focusNode: _searchFocusNode,
                decoration: InputDecoration(
                  hintText: 'What do you want to listen to?',
                  prefixIcon: Icon(Icons.search, color: kGrey, size: 20 * fontScale),
                  filled: true,
                  fillColor: kLightGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8 * fontScale),
                    borderSide: BorderSide.none,
                  ),
                  hintStyle: GoogleFonts.montserrat(
                    color: kGrey,
                    fontSize: 16 * fontScale,
                  ),
                ),
                style: GoogleFonts.montserrat(
                  color: kWhite,
                  fontSize: 16 * fontScale,
                ),
              ),
              SizedBox(height: 20 * paddingScale),
              Expanded(
                child: Consumer<CreatorProvider>(
                  builder: (context, creatorProvider, child) {
                    return _searchController.text.isEmpty
                        ? _buildBrowseAll(
                            creatorProvider.creators,
                            screenWidth,
                            fontScale,
                            paddingScale,
                            isTablet,
                          )
                        : _buildResults(
                            fontScale,
                            paddingScale,
                            isTablet,
                          );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults(
    double fontScale,
    double paddingScale,
    bool isTablet,
  ) {
    if (_filteredCreators.isEmpty && _filteredTracks.isEmpty) {
      return Center(
        child: Text(
          'No results found for "${_searchController.text}"',
          style: GoogleFonts.montserrat(
            color: kGrey,
            fontSize: 16 * fontScale,
          ),
        ),
      );
    }
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (_filteredTracks.isNotEmpty) ...[
          Text(
            'Tracks',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 18 * fontScale,
            ),
          ),
          SizedBox(height: 10 * paddingScale),
          ..._filteredTracks.map((track) => ListTile(
                contentPadding: EdgeInsets.symmetric(vertical: 4 * paddingScale),
                leading: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4 * fontScale),
                    child: CachedNetworkImage(
                      imageUrl: track.thumbnailUrl ?? '',
                      fit: BoxFit.cover,
                      width: 48 * fontScale,
                      height: 48 * fontScale,
                      errorWidget: (c, u, e) => Container(
                        color: kLightGrey,
                        child: Icon(
                          Icons.music_note,
                          size: 24 * fontScale,
                        ),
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
                  track.creatorName ?? '',
                  style: GoogleFonts.montserrat(
                    color: kGrey,
                    fontSize: 14 * fontScale,
                  ),
                ),
                onTap: () {
                  _searchFocusNode.unfocus();
                  Provider.of<AudioProvider>(context, listen: false).playTrack(track);
                },
              )),
          SizedBox(height: 20 * paddingScale),
        ],
        if (_filteredCreators.isNotEmpty) ...[
          Text(
            'Creators',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 18 * fontScale,
            ),
          ),
          SizedBox(height: 10 * paddingScale),
          ..._filteredCreators.map((creator) => ListTile(
                contentPadding: EdgeInsets.symmetric(vertical: 4 * paddingScale),
                leading: CircleAvatar(
                  radius: isTablet ? 30 : 25 * fontScale,
                  backgroundImage: CachedNetworkImageProvider(creator['avatar_url'] ?? ''),
                  child: creator['avatar_url'] == null
                      ? Icon(
                          Icons.person,
                          size: 24 * fontScale,
                        )
                      : null,
                ),
                title: Text(
                  creator['name'],
                  style: GoogleFonts.montserrat(
                    color: kWhite,
                    fontWeight: FontWeight.w600,
                    fontSize: 16 * fontScale,
                  ),
                ),
                onTap: () {
                  _searchFocusNode.unfocus();
                  widget.onCreatorSelected(creator);
                },
              )),
        ],
      ],
    ).animate().fadeIn();
  }

  Widget _buildBrowseAll(
    List<Map<String, dynamic>> creators,
    double screenWidth,
    double fontScale,
    double paddingScale,
    bool isTablet,
  ) {
    final allTracks = creators
        .expand((c) => (c['tracks'] as List? ?? []).map((t) => Track.fromJson({...t, 'creator_name': c['name']})))
        .toList();

    allTracks.sort((a, b) => b.id.compareTo(a.id));
    final newTracks = allTracks.take(10).toList();
    
    final uniqueGenres = allTracks.map((t) => t.genre).whereType<String>().toSet().toList();
    final crossAxisCount = isTablet ? 3 : 2;

    return ListView(
      children: [
        Text(
          'Browse all genres',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 18 * fontScale,
          ),
        ),
        SizedBox(height: 10 * paddingScale),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16 * paddingScale,
            mainAxisSpacing: 16 * paddingScale,
            childAspectRatio: isTablet ? 1.8 : 16 / 9,
          ),
          itemCount: uniqueGenres.length,
          itemBuilder: (context, index) {
            final genre = uniqueGenres[index];
            return _buildGenreCard(
              genre,
              genreColors[genre] ?? Colors.grey.shade800,
              fontScale,
              paddingScale,
            );
          },
        ),
        SizedBox(height: 32 * paddingScale),
        if (newTracks.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New tracks',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  fontSize: 18 * fontScale,
                ),
              ),
              SizedBox(height: 16 * paddingScale),
              SizedBox(
                height: isTablet ? 260 : 220 * fontScale,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: newTracks.length,
                  itemBuilder: (context, index) {
                    final track = newTracks[index];
                    return PlaylistCard(
                      playlist: Playlist(id: track.id.toString(), name: track.title, tracks: [track]),
                      onTap: () {
                        Provider.of<AudioProvider>(context, listen: false).playTrack(track, queue: newTracks);
                      },
                    ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.2);
                  },
                ),
              ),
            ],
          ),
        SizedBox(height: 32 * paddingScale),
        ValueListenableBuilder<Box<Track>>(
          valueListenable: Hive.box<Track>('historyBox').listenable(),
          builder: (context, box, _) {
            final history = box.values.toList().reversed.toList();
            if (history.isEmpty) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recently played',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold,
                    fontSize: 18 * fontScale,
                  ),
                ),
                SizedBox(height: 16 * paddingScale),
                SizedBox(
                  height: isTablet ? 260 : 220 * fontScale,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final track = history[index];
                      return PlaylistCard(
                        playlist: Playlist(id: track.id.toString(), name: track.title, tracks: [track]),
                        onTap: () {
                          Provider.of<AudioProvider>(context, listen: false).playTrack(track, queue: history);
                        },
                      ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.2);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildGenreCard(String title, Color color, double fontScale, double paddingScale) {
    final placeholderImageUrl = 'https://placehold.co/600x400/${color.value.toRadixString(16).substring(2)}/white?text=$title';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GenreDetailScreen(
              genre: title,
              color: color,
              imageUrl: placeholderImageUrl,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8 * fontScale),
        ),
        child: Padding(
          padding: EdgeInsets.all(12 * paddingScale),
          child: Text(
            title,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 18 * fontScale,
              color: kWhite,
            ),
          ),
        ),
      ),
    ).animate().fadeIn().scale(delay: (title.length * 20).ms);
  }
}