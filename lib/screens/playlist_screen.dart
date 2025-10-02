import 'package:flutter/material.dart';
import 'package:minimuse_frontend/theme/constants.dart';
import 'package:minimuse_frontend/widgets/playlist_thumbnail.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/playlist.dart';


class PlaylistScreen extends StatefulWidget {
  final void Function(Playlist playlist) onPlaylistSelected;

  const PlaylistScreen({super.key, required this.onPlaylistSelected});

  @override
  _PlaylistScreenState createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> with SingleTickerProviderStateMixin {
  final _playlistNameController = TextEditingController();
  late AnimationController _animationController;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _playlistNameController.dispose();
    super.dispose();
  }

  Future<void> _createPlaylist() async {
    final name = _playlistNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Playlist name is required');
      return;
    }
    try {
      final playlist = Playlist(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        tracks: [],
      );
      final playlistBox = Hive.box<Playlist>('playlistBox');
      await playlistBox.put(playlist.id, playlist);
      _playlistNameController.clear();
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Playlist created successfully',
            style: GoogleFonts.montserrat(
              fontSize: 14 * (MediaQuery.of(context).size.width / 360),
              color: kWhite,
            ),
          ),
          backgroundColor: Color(0xFF1DB954),
        ),
      );
    } catch (e) {
      setState(() => _error = 'Failed to create playlist: $e');
    }
  }

  Future<void> _deletePlaylist(String playlistId) async {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          'Delete Playlist',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 20 * fontScale,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this playlist?',
          style: GoogleFonts.montserrat(
            color: Colors.white70,
            fontSize: 16 * fontScale,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.montserrat(
                color: Colors.white70,
                fontSize: 14 * fontScale,
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * paddingScale,
                vertical: 8 * paddingScale,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: GoogleFonts.montserrat(
                color: Colors.redAccent,
                fontSize: 14 * fontScale,
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * paddingScale,
                vertical: 8 * paddingScale,
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
    if (confirm != true) return;
    try {
      final playlistBox = Hive.box<Playlist>('playlistBox');
      await playlistBox.delete(playlistId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Playlist deleted successfully',
            style: GoogleFonts.montserrat(
              fontSize: 14 * fontScale,
              color: kWhite,
            ),
          ),
          backgroundColor: Color(0xFF1DB954),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to delete playlist: $e',
            style: GoogleFonts.montserrat(
              fontSize: 14 * fontScale,
              color: kWhite,
            ),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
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
          'Your Playlists',
          style: GoogleFonts.montserrat(
            fontSize: 24 * fontScale,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16 * paddingScale,
              vertical: 8 * paddingScale,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _playlistNameController,
                    decoration: InputDecoration(
                      labelText: 'New Playlist',
                      prefixIcon: Icon(
                        Icons.playlist_add,
                        color: Color(0xFF1DB954),
                        size: 20 * fontScale,
                      ),
                      filled: true,
                      fillColor: const Color(0xFF2A2A2A),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10 * fontScale),
                        borderSide: BorderSide.none,
                      ),
                      labelStyle: GoogleFonts.montserrat(
                        color: Colors.white54,
                        fontSize: 14 * fontScale,
                      ),
                    ),
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 16 * fontScale,
                    ),
                  ).animate().slideX(duration: 400.ms),
                ),
                SizedBox(width: 8 * paddingScale),
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1DB954), Color(0xFF17A145)],
                    ),
                    borderRadius: BorderRadius.circular(30 * fontScale),
                  ),
                  child: ElevatedButton(
                    onPressed: _createPlaylist,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16 * paddingScale,
                        vertical: 12 * paddingScale,
                      ),
                    ),
                    child: Text(
                      'Create',
                      style: GoogleFonts.montserrat(
                        fontSize: 14 * fontScale,
                        fontWeight: FontWeight.w600,
                        color: kWhite,
                      ),
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16 * paddingScale),
              child: Text(
                _error!,
                style: GoogleFonts.montserrat(
                  color: Colors.redAccent,
                  fontSize: 14 * fontScale,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms),
            ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<Playlist>('playlistBox').listenable(),
              builder: (context, Box<Playlist> box, _) {
                final playlists = box.values.toList();
                if (_isLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF1DB954),
                      strokeWidth: 4 * fontScale,
                    ),
                  ).animate().fadeIn(duration: 400.ms);
                }
                if (playlists.isEmpty) {
                  return Center(
                    child: Text(
                      'No playlists yet. Create one above!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 16 * fontScale,
                        color: Colors.white70,
                      ),
                    ).animate().fadeIn(duration: 400.ms),
                  );
                }
                return ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8 * paddingScale,
                    vertical: 8 * paddingScale,
                  ),
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final playlist = playlists[index];
                    return ListTile(
                      leading: PlaylistThumbnail(
                        playlist: playlist,
                        size: isTablet ? 60 : 50 * fontScale,
                      ),
                      title: Text(
                        playlist.name,
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                          color: kWhite,
                          fontSize: 16 * fontScale,
                        ),
                      ),
                      subtitle: Text(
                        '${playlist.tracks.length} track${playlist.tracks.length == 1 ? '' : 's'}',
                        style: GoogleFonts.montserrat(
                          color: kGrey,
                          fontSize: 12 * fontScale,
                        ),
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          color: kGrey,
                          size: 24 * fontScale,
                        ),
                        onPressed: () => _deletePlaylist(playlist.id),
                      ),
                      onTap: () {
                        widget.onPlaylistSelected(playlist);
                      },
                    ).animate().fadeIn(duration: 400.ms, delay: (index * 50).ms);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}