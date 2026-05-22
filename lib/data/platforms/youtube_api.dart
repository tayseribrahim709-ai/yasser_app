import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/platform_result.dart';

class YouTubeApi {
  static const String _baseUrl = 'https://www.googleapis.com/youtube/v3';
  String? _apiKey;

  void setApiKey(String apiKey) {
    _apiKey = apiKey;
  }

  Future<List<PlatformResult>> getArtistVideos(String channelId) async {
    if (_apiKey == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search?part=snippet&channelId=$channelId&maxResults=20&type=video&key=$_apiKey'),
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final items = data['items'] as List? ?? [];
      
      return items.map((item) {
        final snippet = item['snippet'];
        return PlatformResult(
          platformName: 'youtube',
          title: snippet['title'] ?? '',
          url: 'https://www.youtube.com/watch?v=${item['id']['videoId']}',
          thumbnailUrl: snippet['thumbnails']?['high']?['url'] ?? snippet['thumbnails']?['default']?['url'],
          platformId: item['id']['videoId'],
          contentType: 'video',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PlatformResult>> getPopularUploads(String channelId) async {
    if (_apiKey == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search?part=snippet&channelId=$channelId&maxResults=10&type=video&order=viewCount&key=$_apiKey'),
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final items = data['items'] as List? ?? [];

      return items.map((item) {
        final snippet = item['snippet'];
        return PlatformResult(
          platformName: 'youtube',
          title: snippet['title'] ?? '',
          url: 'https://www.youtube.com/watch?v=${item['id']['videoId']}',
          thumbnailUrl: snippet['thumbnails']?['high']?['url'] ?? snippet['thumbnails']?['default']?['url'],
          platformId: item['id']['videoId'],
          contentType: 'video',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<String?> getChannelIdByHandle(String handle) async {
    if (_apiKey == null) return null;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search?part=snippet&q=$handle&maxResults=1&type=channel&key=$_apiKey'),
      );

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      final items = data['items'] as List? ?? [];
      if (items.isEmpty) return null;

      return items[0]['id']['channelId'];
    } catch (_) {
      return null;
    }
  }
}
