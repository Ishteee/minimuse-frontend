import 'dart:math';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/track.dart';
import '../models/playlist.dart';
import '../services/api_service.dart';
import '../theme/constants.dart';

enum RepeatMode { off, all, one }

// We've renamed the widget to reflect its new purpose.
class _AddToPlaylistSheetContent extends StatefulWidget {
  final Track track;
  const _AddToPlaylistSheetContent({required this.track});

  @override
  State<_AddToPlaylistSheetContent> createState() => _AddToPlaylistSheetContentState();
}

class _AddToPlaylistSheetContentState extends State<_AddToPlaylistSheetContent> {
  late final TextEditingController _playlistNameController;
  late final Box<Playlist> _playlistBox;

  @override
  void initState() {
    super.initState();
    _playlistNameController = TextEditingController();
    _playlistBox = Hive.box<Playlist>('playlistBox');
  }

  @override
  void dispose() {
    _playlistNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // This Padding automatically adjusts when the keyboard appears, pushing the content up.
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Make the sheet only as tall as needed
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handlebar for visual cue
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: kGrey,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Title
            Text(
              'Add to Playlist',
              style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            // Scrollable list of existing playlists
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ..._playlistBox.values.map((playlist) => ListTile(
                        leading: const Icon(Icons.queue_music, color: kGrey),
                        title: Text(
                          playlist.name,
                          style: GoogleFonts.montserrat(fontSize: 16, color: Colors.white70),
                        ),
                        onTap: () async {
                          if (playlist.tracks.any((t) => t.id == widget.track.id)) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Track is already in "${playlist.name}"'), backgroundColor: Colors.orangeAccent),
                            );
                            return;
                          }
                          final updatedTracks = List<Track>.from(playlist.tracks)..add(widget.track);
                          await _playlistBox.put(playlist.key, playlist.copyWith(tracks: updatedTracks));
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Added "${widget.track.title}" to "${playlist.name}"'), backgroundColor: kGreen),
                          );
                        },
                      )),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // "Create new" section
            TextField(
              controller: _playlistNameController,
              decoration: InputDecoration(
                labelText: 'New Playlist Name',
                filled: true,
                fillColor: const Color(0xFF3A3A3A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                labelStyle: GoogleFonts.montserrat(color: Colors.white54),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_circle, color: kGreen),
                  onPressed: () async {
                    if (_playlistNameController.text.isNotEmpty) {
                      final newPlaylist = Playlist(id: const Uuid().v4(), name: _playlistNameController.text, tracks: [widget.track]);
                      await _playlistBox.put(newPlaylist.id, newPlaylist);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Created and added "${widget.track.title}" to "${_playlistNameController.text}"'),
                          backgroundColor: kGreen,
                        ),
                      );
                    }
                  },
                ),
              ),
              style: GoogleFonts.montserrat(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class AudioProvider extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Track? _currentTrack;
  String? _creatorName;
  List<Track> _queue = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  String? _error;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  int? _listenerId;

  bool _isShuffleEnabled = false;
  RepeatMode _repeatMode = RepeatMode.off;

  Track? get currentTrack => _currentTrack;
  String? get creatorName => _creatorName;
  List<Track> get queue => _queue;
  bool get isPlaying => _isPlaying;
  String? get error => _error;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isShuffleEnabled => _isShuffleEnabled;
  RepeatMode get repeatMode => _repeatMode;

  void setListenerId(int? listenerId) {
    _listenerId = listenerId;
    notifyListeners();
  }

  AudioProvider() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlaying = state == PlayerState.playing;
      notifyListeners();
    });
    _audioPlayer.onPositionChanged.listen((position) {
      _position = position;
      notifyListeners();
    });
    _audioPlayer.onDurationChanged.listen((duration) {
      _duration = duration;
      notifyListeners();
    });
    _audioPlayer.onPlayerComplete.listen((_) {
      if (_repeatMode == RepeatMode.one && _currentTrack != null) {
        playTrack(_currentTrack!, queue: _queue, creatorName: _creatorName);
      } else {
        nextTrack();
      }
    });
  }

  void toggleShuffle() {
    _isShuffleEnabled = !_isShuffleEnabled;
    notifyListeners();
  }

  void cycleRepeatMode() {
    if (_repeatMode == RepeatMode.off) {
      _repeatMode = RepeatMode.all;
    } else if (_repeatMode == RepeatMode.all) {
      _repeatMode = RepeatMode.one;
    } else {
      _repeatMode = RepeatMode.off;
    }
    notifyListeners();
  }

  Future<void> playTrack(Track track, {List<Track>? queue, String? creatorName}) async {
    try {
      _error = null;
      // This function is for starting a track, so we always stop and play.
      // The logic to handle tapping the same track twice is now simply to restart it.

      // 1. Set the queue for next/previous functionality
      if (queue != null) {
        _queue = queue;
        _currentIndex = _queue.indexWhere((t) => t.id == track.id);
      } else {
        _queue = [track];
        _currentIndex = 0;
      }

      // 2. Stop any current playback and start the new track from the beginning
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(track.audioUrl));

      // 3. Update the provider's state
      _currentTrack = track;
      _creatorName = creatorName ?? track.creatorName ?? 'Unknown';
      _isPlaying = true;

      // 4. Log the track to the "Recently Played" history
      await _logPlayedTrack(track);

      // 5. Log the play event to your backend for analytics
      if (_listenerId != null) {
        await http.post(
          Uri.parse('${ApiService.baseUrl}/plays'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'listener_id': _listenerId,
            'track_id': track.id,
          }),
        );
      }
      
      notifyListeners();
    } catch (e) {
      _error = 'Failed to play track: $e';
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> _logPlayedTrack(Track track) async {
    final historyBox = Hive.box<Track>('historyBox');
    final existingIndex = historyBox.values.toList().indexWhere((t) => t.id == track.id);
    if (existingIndex != -1) {
      await historyBox.deleteAt(existingIndex);
    }
    await historyBox.add(track);
    if (historyBox.length > 20) {
      await historyBox.deleteAt(0);
    }
  }

  Future<void> playPlaylist(List<Track> tracks, int startIndex, String creatorName) async {
    if (tracks.isEmpty || startIndex < 0 || startIndex >= tracks.length) return;
    await playTrack(tracks[startIndex], queue: tracks, creatorName: creatorName);
  }

  Future<void> resumeTrack() async {
    try {
      await _audioPlayer.resume();
    } catch (e) {
      _error = 'Failed to resume track: $e';
      notifyListeners();
    }
  }

  Future<void> pauseTrack() async {
    try {
      await _audioPlayer.pause();
    } catch (e) {
      _error = 'Failed to pause track: $e';
      notifyListeners();
    }
  }

  Future<void> stopTrack({bool clearTrack = true}) async {
    try {
      await _audioPlayer.stop();
      if (clearTrack) {
        _currentTrack = null;
        _creatorName = null;
        _queue = [];
        _currentIndex = -1;
        _error = null;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to stop track: $e';
      notifyListeners();
    }
  }

  Future<void> seek(Duration position) async {
    try {
      await _audioPlayer.seek(position);
      _position = position;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to seek: $e';
      notifyListeners();
    }
  }

  Future<void> nextTrack() async {
    if (_queue.isEmpty) return;

    if (_isShuffleEnabled) {
      _currentIndex = Random().nextInt(_queue.length);
      await playTrack(_queue[_currentIndex], queue: _queue, creatorName: _queue[_currentIndex].creatorName);
      return;
    }

    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      await playTrack(_queue[_currentIndex], queue: _queue, creatorName: _queue[_currentIndex].creatorName);
    } else if (_repeatMode == RepeatMode.all) {
      _currentIndex = 0;
      await playTrack(_queue[_currentIndex], queue: _queue, creatorName: _queue[_currentIndex].creatorName);
    }  
    else {
      await stopTrack(clearTrack: false);
    }
  }

  Future<void> previousTrack() async {
    if (_queue.isEmpty || _currentIndex <= 0) return;



    if (_currentIndex > 0) {
      _currentIndex--;
      await playTrack(_queue[_currentIndex], queue: _queue, creatorName: _queue[_currentIndex].creatorName);
    }
  }

  Future<void> showAddToPlaylist(BuildContext context, Track track) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true, // This is CRUCIAL for keyboard handling
      backgroundColor: const Color(0xFF2A2A2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return _AddToPlaylistSheetContent(track: track);
      },
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}