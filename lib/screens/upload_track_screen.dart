import 'dart:io';

import 'package:flutter/material.dart';
import 'package:minimuse_frontend/theme/constants.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/user_provider.dart';
import '../services/api_service.dart';

class UploadTrackScreen extends StatefulWidget {
  final int? trackId;
  final String? initialTitle;
  final String? initialAudioUrl;
  final String? initialThumbnailUrl;

  const UploadTrackScreen({
    super.key,
    this.trackId,
    this.initialTitle,
    this.initialAudioUrl,
    this.initialThumbnailUrl,
  });

  @override
  _UploadTrackScreenState createState() => _UploadTrackScreenState();
}

class _UploadTrackScreenState extends State<UploadTrackScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _audioUrlController = TextEditingController();
  final _thumbnailUrlController = TextEditingController();
  String? _selectedGenre;
  final List<String> _genres = ['Rap', 'EDM', 'Pop', 'Rock', 'Evergreen', 'Chill'];
  final AudioPlayer _previewPlayer = AudioPlayer();
  bool _isLoading = false;
  String? _error;
  bool _isPlayingPreview = false;
  bool _useAudioFile = false;
  bool _useThumbnailFile = false;
  PlatformFile? _audioFile;
  PlatformFile? _thumbnailFile;
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    if (widget.initialTitle != null)
      _titleController.text = widget.initialTitle!;
    if (widget.initialAudioUrl != null)
      _audioUrlController.text = widget.initialAudioUrl!;
    if (widget.initialThumbnailUrl != null)
      _thumbnailUrlController.text = widget.initialThumbnailUrl!;
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _audioUrlController.dispose();
    _thumbnailUrlController.dispose();
    _previewPlayer.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  Future<void> _pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3'],
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes == null && file.path == null) {
          throw Exception('Selected audio file has no data');
        }
        setState(() {
          _audioFile = file;
          _audioUrlController.text = _audioFile?.name ?? '';
        });
      }
    } catch (e) {
      setState(() => _error = 'Failed to pick audio file: $e');
    }
  }

  Future<void> _pickThumbnailFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes == null && file.path == null) {
          throw Exception('Selected thumbnail file has no data');
        }
        setState(() {
          _thumbnailFile = file;
          _thumbnailUrlController.text = '';
        });
      }
    } catch (e) {
      setState(() => _error = 'Failed to pick thumbnail file: $e');
    }
  }

  Future<void> _submitTrack() async {
    if (!_formKey.currentState!.validate()) return;
    if (_useAudioFile &&
        (_audioFile == null ||
            (_audioFile!.bytes == null && _audioFile!.path == null))) {
      setState(() => _error = 'Please select a valid audio file');
      return;
    }
    if (_useThumbnailFile &&
        (_thumbnailFile == null ||
            (_thumbnailFile!.bytes == null && _thumbnailFile!.path == null))) {
      setState(() => _error = 'Please select a valid thumbnail file');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      if (user == null) {
        throw Exception('User not logged in. Please log in as a creator.');
      }
      if (user.role != 'creator') {
        throw Exception('Only creators can upload or edit tracks.');
      }
      if (widget.trackId != null) {
        await ApiService().updateTrack(
          creatorId: user.id,
          trackId: widget.trackId!,
          title: _titleController.text,
          audioUrl: _audioUrlController.text,
          thumbnailUrl: _thumbnailUrlController.text.isEmpty
              ? null
              : _thumbnailUrlController.text,
          audioFile: _useAudioFile ? _audioFile : null,
          thumbnailFile: _useThumbnailFile ? _thumbnailFile : null,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Track updated successfully'),
            backgroundColor: Color(0xFF1DB954),
          ),
        );
      } else {
        await ApiService().uploadTrack(
          creatorId: user.id,
          title: _titleController.text,
          audioUrl: _audioUrlController.text,
          thumbnailUrl: _thumbnailUrlController.text.isEmpty
              ? null
              : _thumbnailUrlController.text,
          audioFile: _useAudioFile ? _audioFile : null,
          thumbnailFile: _useThumbnailFile ? _thumbnailFile : null,
          genre: _selectedGenre,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Track uploaded successfully'),
            backgroundColor: Color(0xFF1DB954),
          ),
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        _error =
            'Failed to ${widget.trackId != null ? 'update' : 'upload'} track: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _previewAudio() async {
    if (_audioUrlController.text.isEmpty && _audioFile == null) {
      setState(() => _error = 'No audio source selected');
      return;
    }
    if (_useAudioFile && (_audioFile == null || _audioFile!.path == null)) {
      setState(() => _error = 'Selected audio file is invalid');
      return;
    }
    setState(() => _isPlayingPreview = !_isPlayingPreview);
    try {
      if (_isPlayingPreview) {
        if (_useAudioFile && _audioFile != null && _audioFile!.path != null) {
          await _previewPlayer.play(DeviceFileSource(_audioFile!.path!));
        } else if (_audioUrlController.text.isNotEmpty) {
          final uri = Uri.tryParse(_audioUrlController.text);
          if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
            throw Exception('Invalid audio URL');
          }
          await _previewPlayer.play(UrlSource(_audioUrlController.text));
        } else {
          throw Exception('No valid audio source provided');
        }
      } else {
        await _previewPlayer.stop();
      }
    } catch (e) {
      setState(() {
        _error = 'Preview failed: $e';
        _isPlayingPreview = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;


    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.trackId != null ? 'Edit Track' : 'Upload Track',
          style: GoogleFonts.montserrat(
            fontSize: 24 * fontScale,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white70,
            size: 28 * fontScale,
          ),
          onPressed: () async {
            await _previewPlayer.stop();
            Navigator.pop(context);
          },
        ).animate().fadeIn(duration: 400.ms).scale(),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF121212), Color(0xFF1E1E1E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth * 0.05 * paddingScale,
                vertical: 16 * paddingScale,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.trackId != null
                          ? 'Edit your track'
                          : 'Add a new track',
                      style: GoogleFonts.montserrat(
                        fontSize: 20 * fontScale,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ).animate().fadeIn(duration: 400.ms),
                    SizedBox(height: 16 * paddingScale),
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Track Title',
                        prefixIcon: Icon(
                          Icons.music_note,
                          color: Color(0xFF1DB954),
                          size: 24 * fontScale,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF2A2A2A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10 * fontScale),
                          borderSide: BorderSide.none,
                        ),
                        labelStyle: GoogleFonts.montserrat(
                          color: Colors.white54,
                          fontSize: 16 * fontScale,
                        ),
                      ),
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 16 * fontScale,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ).animate().slideY(duration: 400.ms, delay: 100.ms),
                    SizedBox(height: 16 * paddingScale),
                    DropdownButtonFormField<String>(
                      value: _selectedGenre,
                      items: _genres.map((String genre) {
                        return DropdownMenuItem<String>(
                          value: genre,
                          child: Text(
                            genre,
                            style: GoogleFonts.montserrat(
                              fontSize: 16 * fontScale,
                              color: Colors.white,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          _selectedGenre = newValue;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Genre (optional)',
                        prefixIcon: Icon(
                          Icons.category,
                          color: kGreen,
                          size: 24 * fontScale,
                        ),
                        filled: true,
                        fillColor: kLightGrey,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10 * fontScale),
                          borderSide: BorderSide.none,
                        ),
                        labelStyle: GoogleFonts.montserrat(
                          color: Colors.white54,
                          fontSize: 16 * fontScale,
                        ),
                      ),
                      dropdownColor: kDarkGrey,
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 16 * fontScale,
                      ),
                    ).animate().slideY(duration: 400.ms, delay: 200.ms),
                    SizedBox(height: 16 * paddingScale),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Audio Source',
                            style: GoogleFonts.montserrat(
                              fontSize: 16 * fontScale,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        Switch(
                          value: _useAudioFile,
                          activeColor: const Color(0xFF1DB954),
                          onChanged: (value) {
                            setState(() {
                              _useAudioFile = value;
                              _audioUrlController.clear();
                              _audioFile = null;
                            });
                          },
                        ),
                        Text(
                          _useAudioFile ? 'File' : 'URL',
                          style: GoogleFonts.montserrat(
                            fontSize: 14 * fontScale,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
                    SizedBox(height: 8 * paddingScale),
                    _useAudioFile
                        ? GestureDetector(
                            onTap: _pickAudioFile,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                vertical: 12 * paddingScale,
                                horizontal: 16 * paddingScale,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2A),
                                borderRadius: BorderRadius.circular(10 * fontScale),
                              ),
                              child: Text(
                                _audioFile != null
                                    ? _audioFile!.name
                                    : 'Select Audio File (MP3)',
                                style: GoogleFonts.montserrat(
                                  color: Colors.white70,
                                  fontSize: 16 * fontScale,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ).animate().slideY(duration: 400.ms, delay: 400.ms)
                        : TextFormField(
                            controller: _audioUrlController,
                            decoration: InputDecoration(
                              labelText: 'Audio URL',
                              prefixIcon: Icon(
                                Icons.audiotrack,
                                color: Color(0xFF1DB954),
                                size: 24 * fontScale,
                              ),
                              filled: true,
                              fillColor: const Color(0xFF2A2A2A),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10 * fontScale),
                                borderSide: BorderSide.none,
                              ),
                              labelStyle: GoogleFonts.montserrat(
                                color: Colors.white54,
                                fontSize: 16 * fontScale,
                              ),
                            ),
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 16 * fontScale,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter an audio URL';
                              }
                              final uri = Uri.tryParse(value);
                              if (uri == null ||
                                  !uri.hasScheme ||
                                  !uri.hasAuthority) {
                                return 'Please enter a valid URL';
                              }
                              return null;
                            },
                          ).animate().slideY(duration: 400.ms, delay: 400.ms),
                    SizedBox(height: 16 * paddingScale),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Thumbnail Source',
                            style: GoogleFonts.montserrat(
                              fontSize: 16 * fontScale,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        Switch(
                          value: _useThumbnailFile,
                          activeColor: const Color(0xFF1DB954),
                          onChanged: (value) {
                            setState(() {
                              _useThumbnailFile = value;
                              _thumbnailUrlController.clear();
                              _thumbnailFile = null;
                            });
                          },
                        ),
                        Text(
                          _useThumbnailFile ? 'File' : 'URL',
                          style: GoogleFonts.montserrat(
                            fontSize: 14 * fontScale,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms, delay: 500.ms),
                    SizedBox(height: 8 * paddingScale),
                    _useThumbnailFile
                        ? GestureDetector(
                            onTap: _pickThumbnailFile,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                vertical: 12 * paddingScale,
                                horizontal: 16 * paddingScale,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2A),
                                borderRadius: BorderRadius.circular(10 * fontScale),
                              ),
                              child: Text(
                                _thumbnailFile != null
                                    ? _thumbnailFile!.name
                                    : 'Select Thumbnail (Image)',
                                style: GoogleFonts.montserrat(
                                  color: Colors.white70,
                                  fontSize: 16 * fontScale,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ).animate().slideY(duration: 400.ms, delay: 600.ms)
                        : TextFormField(
                            controller: _thumbnailUrlController,
                            decoration: InputDecoration(
                              labelText: 'Thumbnail URL (optional)',
                              prefixIcon: Icon(
                                Icons.image,
                                color: Color(0xFF1DB954),
                                size: 24 * fontScale,
                              ),
                              filled: true,
                              fillColor: const Color(0xFF2A2A2A),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10 * fontScale),
                                borderSide: BorderSide.none,
                              ),
                              labelStyle: GoogleFonts.montserrat(
                                color: Colors.white54,
                                fontSize: 16 * fontScale,
                              ),
                            ),
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 16 * fontScale,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) return null;
                              final uri = Uri.tryParse(value);
                              if (uri == null ||
                                  !uri.hasScheme ||
                                  !uri.hasAuthority) {
                                return 'Please enter a valid URL';
                              }
                              return null;
                            },
                          ).animate().slideY(duration: 400.ms, delay: 600.ms),
                    SizedBox(height: 16 * paddingScale),
                    if (_useThumbnailFile &&
                        _thumbnailFile != null &&
                        (_thumbnailFile!.bytes != null ||
                            _thumbnailFile!.path != null))
                      kIsWeb && _thumbnailFile!.bytes != null
                          ? Image.memory(
                              _thumbnailFile!.bytes!,
                              width: 100 * fontScale,
                              height: 100 * fontScale,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                debugPrint(
                                  'Thumbnail preview error (web): $error',
                                );
                                return Icon(
                                  Icons.music_note,
                                  size: 50 * fontScale,
                                  color: Colors.white70,
                                );
                              },
                            ).animate().fadeIn(duration: 400.ms, delay: 700.ms)
                          : Image.file(
                              File(_thumbnailFile!.path!),
                              width: 100 * fontScale,
                              height: 100 * fontScale,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                debugPrint(
                                  'Thumbnail preview error (mobile): $error',
                                );
                                return Icon(
                                  Icons.music_note,
                                  size: 50 * fontScale,
                                  color: Colors.white70,
                                );
                              },
                            ).animate().fadeIn(duration: 400.ms, delay: 700.ms)
                    else if (_thumbnailUrlController.text.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8 * fontScale),
                        child: CachedNetworkImage(
                          imageUrl: _thumbnailUrlController.text,
                          width: 100 * fontScale,
                          height: 100 * fontScale,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => CircularProgressIndicator(
                            color: Color(0xFF1DB954),
                            strokeWidth: 4 * fontScale,
                          ),
                          errorWidget: (context, url, error) {
                            debugPrint(
                              'Thumbnail preview error: $error for URL: $url',
                            );
                            return Icon(
                              Icons.music_note,
                              size: 50 * fontScale,
                              color: Colors.white70,
                            );
                          },
                        ),
                      ).animate().fadeIn(duration: 400.ms, delay: 700.ms),
                    SizedBox(height: 16 * paddingScale),
                    GestureDetector(
                      onTapDown: (_) => _bounceController.forward(),
                      onTapUp: (_) => _bounceController.reverse(),
                      onTapCancel: () => _bounceController.reverse(),
                      child: ScaleTransition(
                        scale: _bounceAnimation,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1DB954), Color(0xFF17A145)],
                            ),
                            borderRadius: BorderRadius.circular(30 * fontScale),
                          ),
                          child: ElevatedButton(
                            onPressed:
                                (_audioUrlController.text.isEmpty &&
                                    _audioFile == null)
                                ? null
                                : _previewAudio,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.symmetric(
                                horizontal: 24 * paddingScale,
                                vertical: 12 * paddingScale,
                              ),
                            ),
                            child: Text(
                              _isPlayingPreview
                                  ? 'Stop Preview'
                                  : 'Preview Audio',
                              style: GoogleFonts.montserrat(
                                fontSize: 14 * fontScale,
                                fontWeight: FontWeight.w600,
                                color: kWhite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 800.ms),
                    SizedBox(height: 16 * paddingScale),
                    _isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF1DB954),
                              strokeWidth: 4 * fontScale,
                            ),
                          ).animate().fadeIn(duration: 400.ms)
                        : GestureDetector(
                            onTapDown: (_) => _bounceController.forward(),
                            onTapUp: (_) => _bounceController.reverse(),
                            onTapCancel: () => _bounceController.reverse(),
                            child: ScaleTransition(
                              scale: _bounceAnimation,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1DB954),
                                      Color(0xFF17A145),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(30 * fontScale),
                                ),
                                child: ElevatedButton(
                                  onPressed: _submitTrack,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 32 * paddingScale,
                                      vertical: 16 * paddingScale,
                                    ),
                                  ),
                                  child: Text(
                                    widget.trackId != null
                                        ? 'Update Track'
                                        : 'Upload Track',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 16 * fontScale,
                                      fontWeight: FontWeight.w600,
                                      color: kWhite,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ).animate().fadeIn(duration: 400.ms, delay: 900.ms),
                    if (_error != null)
                      Padding(
                        padding: EdgeInsets.only(top: 16 * paddingScale),
                        child: Text(
                          _error!,
                          style: GoogleFonts.montserrat(
                            fontSize: 14 * fontScale,
                            color: Colors.redAccent,
                          ),
                        ).animate().fadeIn(duration: 400.ms),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}