import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/platform_result.dart';

class SoundCloudApi {
  static const String _baseUrl = 'https://api.soundcloud.com';
  String? _clientId;

  void setClientId(String clientId) {
    _clientId = clientId;
  }

  Future<List<PlatformResult>> getUserTracks(String userId) async {
    if (_clientId == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$userId/tracks?client_id=$_clientId&limit=20'),
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as List? ?? [];
      return data.map((track) {
        return PlatformResult(
          platformName: 'soundcloud',
          title: track['title'] ?? '',
          url: track['permalink_url'],
          thumbnailUrl: track['artwork_url'] ?? track['user']?['avatar_url'],
          platformId: track['id']?.toString(),
          duration: track['duration']?.toString(),
          viewCount: track['playback_count']?.toString(),
          contentType: 'song',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PlatformResult>> searchTracks(String query) async {
    if (_clientId == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/tracks?q=${Uri.encodeComponent(query)}&client_id=$_clientId&limit=20'),
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as List? ?? [];
      return data.map((track) {
        return PlatformResult(
          platformName: 'soundcloud',
          title: track['title'] ?? '',
          url: track['permalink_url'],
          thumbnailUrl: track['artwork_url'] ?? track['user']?['avatar_url'],
          platformId: track['id']?.toString(),
          duration: track['duration']?.toString(),
          viewCount: track['playback_count']?.toString(),
          contentType: 'song',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PlatformResult>> getUserPlaylists(String userId) async {
    if (_clientId == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$userId/playlists?client_id=$_clientId&limit=10'),
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as List? ?? [];
      return data.map((playlist) {
        return PlatformResult(
          platformName: 'soundcloud',
          title: playlist['title'] ?? '',
          url: playlist['permalink_url'],
          thumbnailUrl: playlist['artwork_url'],
          platformId: playlist['id']?.toString(),
          contentType: 'song',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
