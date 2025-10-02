import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/user_provider.dart';
import '../services/api_service.dart';
import '../theme/constants.dart';
import 'upload_track_screen.dart';

class CreatorMusicScreen extends StatefulWidget {
  const CreatorMusicScreen({super.key});

  @override
  State<CreatorMusicScreen> createState() => _CreatorMusicScreenState();
}

class _CreatorMusicScreenState extends State<CreatorMusicScreen> {
  Future<List<Map<String, dynamic>>>? _tracksFuture;

  @override
  void initState() {
    super.initState();
    _fetchTracks();
  }

  void _fetchTracks() {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user != null) {
      setState(() {
        _tracksFuture = ApiService().getCreatorTracks(user.id);
      });
    }
  }

  Future<void> _editTrack(int trackId, String currentTitle, String currentAudioUrl, String? currentThumbnailUrl) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UploadTrackScreen(
          trackId: trackId,
          initialTitle: currentTitle,
          initialAudioUrl: currentAudioUrl,
          initialThumbnailUrl: currentThumbnailUrl,
        ),
      ),
    );
    if (result == true) _fetchTracks();
  }

  Future<void> _deleteTrack(int trackId) async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) return;

    final bool? confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kDarkGrey,
        title: Text('Delete Track?', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
        content: const Text('This action cannot be undone. Are you sure you want to permanently delete this track?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // User cancelled
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true), // User confirmed
            child: Text('DELETE', style: TextStyle(color: Colors.red.shade300)),
          ),
        ],
      ),
    );


    if (confirmDelete == true) {
      try {

        await ApiService().deleteTrack(creatorId: user.id, trackId: trackId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Track deleted successfully'),
              backgroundColor: kGreen,
              duration: Duration(seconds: 2),
            ),
          );
        }
        
        _fetchTracks();

      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete track: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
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
        toolbarHeight: isTablet ? 80 * fontScale : 70 * fontScale,
        title: Text(
          'My Music',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 24 * fontScale,
            color: kWhite,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _tracksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: kGreen,
                strokeWidth: 4 * fontScale,
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Failed to load tracks: ${snapshot.error}',
                style: GoogleFonts.montserrat(
                  fontSize: 16 * fontScale,
                  color: Colors.redAccent,
                ),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'You haven\'t uploaded any tracks yet.',
                style: GoogleFonts.montserrat(
                  fontSize: 16 * fontScale,
                  color: kGrey,
                ),
              ),
            );
          }

          final tracks = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.symmetric(
              horizontal: 16 * paddingScale,
              vertical: 16 * paddingScale,
            ),
            itemCount: tracks.length,
            itemBuilder: (context, index) {
              final track = tracks[index];
              return ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16 * paddingScale,
                  vertical: 8 * paddingScale,
                ),
                leading: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4 * fontScale),
                    child: CachedNetworkImage(
                      imageUrl: track['thumbnail_url'] ?? '',
                      width: 50 * fontScale,
                      height: 50 * fontScale,
                      fit: BoxFit.cover,
                      errorWidget: (c, u, e) => Container(
                        color: kLightGrey,
                        child: Icon(
                          Icons.music_note,
                          size: 24 * fontScale,
                          color: kGrey,
                        ),
                      ),
                    ),
                  ),
                ),
                title: Text(
                  track['title'],
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w600,
                    fontSize: 16 * fontScale,
                    color: kWhite,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Track',
                  style: GoogleFonts.montserrat(
                    fontSize: 14 * fontScale,
                    color: kGrey,
                  ),
                ),
                trailing: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    size: 24 * fontScale,
                    color: kGrey,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editTrack(track['id'], track['title'], track['audio_url'], track['thumbnail_url']);
                    } else if (value == 'delete') {
                      _deleteTrack(track['id']);
                    }
                  },
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Text(
                        'Edit',
                        style: GoogleFonts.montserrat(
                          fontSize: 14 * fontScale,
                          color: kWhite,
                        ),
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: GoogleFonts.montserrat(
                          fontSize: 14 * fontScale,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  ],
                  color: kDarkGrey,
                ),
              ).animate().fadeIn(delay: (100 * index).ms);
            },
          );
        },
      ),
    );
  }
}