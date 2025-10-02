import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../models/track.dart';

class AudioPlayerHandler extends BaseAudioHandler {
  final _player = AudioPlayer();
  List<Track> _queue = [];
  int _queueIndex = -1;

  AudioPlayerHandler() {
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        skipToNext();
      }
    });
  }

  MediaItem _trackToMediaItem(Track track) {
    return MediaItem(
      id: track.id.toString(),
      title: track.title,
      artist: track.creatorName,
      artUri: track.thumbnailUrl != null ? Uri.parse(track.thumbnailUrl!) : null,
      extras: {'url': track.audioUrl},
      genre: track.genre,
    );
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async {
    if (_queueIndex < _queue.length - 1) {
      _queueIndex++;
      await playMediaItem(_trackToMediaItem(_queue[_queueIndex]));
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_queueIndex > 0) {
      _queueIndex--;
      await playMediaItem(_trackToMediaItem(_queue[_queueIndex]));
    }
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    return super.stop();
  }

  Future<void> playTrack(Track track, {List<Track>? queue}) async {
    if (queue != null) {
      _queue = queue;
      _queueIndex = _queue.indexWhere((t) => t.id == track.id);
    } else {
      _queue = [track];
      _queueIndex = 0;
    }
    await playMediaItem(_trackToMediaItem(track));
  }

  @override
  Future<void> playMediaItem(MediaItem mediaItem) async {
    this.mediaItem.add(mediaItem.copyWith(duration: _player.duration));
    try {
      final url = mediaItem.extras!['url'] as String;
      await _player.setAudioSource(AudioSource.uri(Uri.parse(url)));
      play();
    } catch (e) {
      print("Error playing media item: $e");
    }
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        _player.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }
}