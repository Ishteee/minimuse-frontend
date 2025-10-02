import 'package:hive/hive.dart';
import 'track.dart';

part 'playlist.g.dart';

@HiveType(typeId: 1)
class Playlist extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  List<Track> tracks;

  Playlist({
    required this.id,
    required this.name,
    List<Track>? tracks,
  }) : tracks = tracks ?? [];

  Playlist copyWith({
    String? id,
    String? name,
    List<Track>? tracks,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      tracks: tracks ?? this.tracks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tracks': tracks.map((track) => track.toJson()).toList(),
    };
  }
}