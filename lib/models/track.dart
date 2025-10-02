import 'package:hive/hive.dart';

part 'track.g.dart';

@HiveType(typeId: 2)
class Track extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int creatorId;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String audioUrl;

  @HiveField(4)
  final String? thumbnailUrl;

  @HiveField(5)
  final String? creatorName;

  @HiveField(6)
  final String? genre;

  Track({
    required this.id,
    required this.creatorId,
    required this.title,
    required this.audioUrl,
    this.thumbnailUrl,
    this.creatorName,
    this.genre,
  });

  Track copyWith({
    int? id,
    int? creatorId,
    String? title,
    String? audioUrl,
    String? thumbnailUrl,
    String? creatorName,
    String? genre,
  }) {
    return Track(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      title: title ?? this.title,
      audioUrl: audioUrl ?? this.audioUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      creatorName: creatorName ?? this.creatorName,
      genre: genre ?? this.genre,
    );
  }

  factory Track.fromJson(Map<String, dynamic> json) {
    // Skip tracks with null id or creatorId
    if (json['id'] == null || json['creator_id'] == null) {
      throw FormatException('Invalid track data: id or creator_id is null');
    }
    return Track(
      id: json['id'] as int,
      creatorId: json['creator_id'] as int,
      title: json['title'] as String? ?? 'Unknown Title',
      audioUrl: json['audio_url'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String?,
      creatorName: json['creator_name'] as String?,
      genre: json['genre'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creator_id': creatorId,
      'title': title,
      'audio_url': audioUrl,
      'thumbnail_url': thumbnailUrl,
      'creator_name': creatorName,
      'genre': genre,
    };
  }
}