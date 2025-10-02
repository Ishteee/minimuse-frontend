import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '/supabase_config.dart';

class ApiService {
  static const String baseUrl = 'https://minimuse-backend.onrender.com/api';

  Future<List<User>> getUsersByName(String name, String password) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users?name=$name&password=$password'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    }
    throw Exception('Failed to fetch users: ${jsonDecode(response.body)['error']}');
  }

  Future<User> createUser(String name, String role, String password, { String? avatarUrl, PlatformFile? avatarFile }) async {
    
    String? finalAvatarUrl = avatarUrl;

    // If an avatar file is provided, upload it first
    if (avatarFile != null) {
      final fileName = 'user_${name}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final bucket = SupabaseConfig.client.storage.from('avatars');

      if (kIsWeb) {
        // Web upload
        await bucket.uploadBinary(
          fileName,
          avatarFile.bytes!,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
      } else {
        // Mobile upload
        await bucket.upload(
          fileName,
          File(avatarFile.path!),
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
      }
      // Getting the public URL of the uploaded file
      finalAvatarUrl = bucket.getPublicUrl(fileName);
    }
    
    final body = {
      'name': name,
      'role': role,
      'password': password,
      'avatar_url': finalAvatarUrl,
    };

    body.removeWhere((key, value) => value == null || value.isEmpty);
    
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 201) {
      return User.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create user: ${jsonDecode(response.body)['error']}');
  }

  Future<List<Map<String, dynamic>>> getSubscriptions(int listenerId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/subscriptions/$listenerId'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch subscriptions: ${jsonDecode(response.body)['error']}');
  }

  Future<List<Map<String, dynamic>>> getCreators(int? listenerId) async {
    final uri = Uri.parse('$baseUrl/creators').replace(queryParameters: {
      'listener_id': listenerId?.toString(),
      't': DateTime.now().millisecondsSinceEpoch.toString(),
    });
    debugPrint('Fetching creators from: $uri');
    final response = await http.get(uri, headers: {'Content-Type': 'application/json'});
    debugPrint('Response status: ${response.statusCode}, body: ${response.body}');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((creator) {
        final tracks = (creator['tracks'] as List<dynamic>?)?.map((track) => Map<String, dynamic>.from(track)).toList() ?? [];
        debugPrint('Creator ${creator['name']}: ${tracks.length} tracks');
        return {
          'creator_id': creator['creator_id'],
          'name': creator['name'],
          'avatar_url': creator['avatar_url'],
          'is_subscribed': creator['is_subscribed'],
          'subscriber_count': creator['subscriber_count'] ?? 0,
          'tracks': tracks,
        };
      }).toList();
    }
    throw Exception('Failed to fetch creators: ${jsonDecode(response.body)['error']}');
  }

  Future<void> subscribe(int listenerId, int creatorId, bool subscribe) async {
    final response = await http.post(
      Uri.parse('$baseUrl/subscriptions'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'listener_id': listenerId,
        'creator_id': creatorId,
        'action': subscribe ? 'subscribe' : 'unsubscribe',
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to ${subscribe ? 'subscribe' : 'unsubscribe'}: ${jsonDecode(response.body)['error']}');
    }
  }

  Future<Map<String, dynamic>> getAnalytics(int creatorId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/analytics/$creatorId'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch analytics: ${jsonDecode(response.body)['error']}');
  }

  Future<List<Map<String, dynamic>>> getCreatorTracks(int creatorId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tracks/creator/$creatorId'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch creator tracks: ${jsonDecode(response.body)['error']}');
  }

  Future<void> uploadTrack({
    required int creatorId,
    required String title,
    required String audioUrl,
    String? thumbnailUrl,
    String? genre,
    PlatformFile? audioFile,
    PlatformFile? thumbnailFile,
  }) async {
    String finalAudioUrl = audioUrl;
    String? finalThumbnailUrl = thumbnailUrl;

    if (audioFile != null) {
      final fileName = '${creatorId}_${DateTime.now().millisecondsSinceEpoch}.mp3';
      debugPrint('Uploading audio file: $fileName');
      if (kIsWeb) {
        if (audioFile.bytes == null) {
          throw Exception('No audio file data provided');
        }
        await SupabaseConfig.client.storage.from('audio').uploadBinary(
              fileName,
              audioFile.bytes!,
              fileOptions: const FileOptions(contentType: 'audio/mpeg'),
            );
      } else {
        if (audioFile.path == null) {
          throw Exception('No audio file path provided');
        }
        await SupabaseConfig.client.storage.from('audio').upload(
              fileName,
              File(audioFile.path!),
              fileOptions: const FileOptions(contentType: 'audio/mpeg'),
            );
      }
      finalAudioUrl = SupabaseConfig.client.storage.from('audio').getPublicUrl(fileName);
      debugPrint('Audio uploaded, public URL: $finalAudioUrl');
    }

    if (thumbnailFile != null) {
      final fileName = '${creatorId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      debugPrint('Uploading thumbnail file: $fileName');
      if (kIsWeb) {
        if (thumbnailFile.bytes == null) {
          throw Exception('No thumbnail file data provided');
        }
        await SupabaseConfig.client.storage.from('thumbnails').uploadBinary(
              fileName,
              thumbnailFile.bytes!,
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            );
      } else {
        if (thumbnailFile.path == null) {
          throw Exception('No thumbnail file path provided');
        }
        await SupabaseConfig.client.storage.from('thumbnails').upload(
              fileName,
              File(thumbnailFile.path!),
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            );
      }
      finalThumbnailUrl = SupabaseConfig.client.storage.from('thumbnails').getPublicUrl(fileName);
      debugPrint('Thumbnail uploaded, public URL: $finalThumbnailUrl');
    }

    debugPrint('Sending track data to backend: creatorId=$creatorId, title=$title, audioUrl=$finalAudioUrl, thumbnailUrl=$finalThumbnailUrl, genre=$genre');
    final response = await http.post(
      Uri.parse('$baseUrl/tracks'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'creator_id': creatorId,
        'title': title,
        'audio_url': finalAudioUrl,
        'thumbnail_url': finalThumbnailUrl,
        'genre': genre,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to upload track: ${jsonDecode(response.body)['error']}');
    }
    debugPrint('Track uploaded successfully: ${response.body}');
  }

  Future<void> updateTrack({
  required int creatorId,
  required int trackId,
  required String title,
  required String audioUrl,
  String? thumbnailUrl,
  PlatformFile? audioFile,
  PlatformFile? thumbnailFile,
}) async {
  String finalAudioUrl = audioUrl;
  String? finalThumbnailUrl = thumbnailUrl;

  if (audioFile != null) {
    final fileName = '${creatorId}_${trackId}_${DateTime.now().millisecondsSinceEpoch}.mp3';
    if (kIsWeb) {
      if (audioFile.bytes == null) {
        throw Exception('No audio file data provided');
      }
      await SupabaseConfig.client.storage.from('audio').uploadBinary(
            fileName,
            audioFile.bytes!,
            fileOptions: const FileOptions(contentType: 'audio/mpeg'),
          );
    } else {
      if (audioFile.path == null) {
        throw Exception('No audio file path provided');
      }
      await SupabaseConfig.client.storage.from('audio').upload(
            fileName,
            File(audioFile.path!),
            fileOptions: const FileOptions(contentType: 'audio/mpeg'),
          );
    }
    finalAudioUrl = SupabaseConfig.client.storage.from('audio').getPublicUrl(fileName);
  }

  if (thumbnailFile != null) {
    final fileName = '${creatorId}_${trackId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    if (kIsWeb) {
      if (thumbnailFile.bytes == null) {
        throw Exception('No thumbnail file data provided');
      }
      await SupabaseConfig.client.storage.from('thumbnails').uploadBinary(
            fileName,
            thumbnailFile.bytes!,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
    } else {
      if (thumbnailFile.path == null) {
        throw Exception('No thumbnail file path provided');
      }
      await SupabaseConfig.client.storage.from('thumbnails').upload(
            fileName,
            File(thumbnailFile.path!),
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
    }
    finalThumbnailUrl = SupabaseConfig.client.storage.from('thumbnails').getPublicUrl(fileName);
  }

  final response = await http.put(
    Uri.parse('$baseUrl/tracks/$trackId'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'creator_id': creatorId,
      'title': title,
      'audio_url': finalAudioUrl,
      'thumbnail_url': finalThumbnailUrl,
    }),
  );
  if (response.statusCode != 200) {
    throw Exception('Failed to update track: ${jsonDecode(response.body)['error']}');
  }
}

  Future<void> deleteTrack({
    required int creatorId,
    required int trackId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tracks/$trackId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'creator_id': creatorId}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete track: ${jsonDecode(response.body)['error']}');
    }
  }
}