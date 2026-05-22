import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/platform_result.dart';

class AppleMusicApi {
  static const String _baseUrl = 'https://api.music.apple.com/v1';
  String? _developerToken;

  void setDeveloperToken(String token) {
    _developerToken = token;
  }

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $_developerToken',
        'Content-Type': 'application/json',
      };

  Future<List<PlatformResult>> searchArtist(String query) async {
    if (_developerToken == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/catalog/us/search?term=${Uri.encodeComponent(query)}&types=artists&limit=5'),
        headers: _headers,
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final artists = data['results']?['artists']?['data'] as List? ?? [];

      return artists.map((artist) {
        final attrs = artist['attributes'];
        return PlatformResult(
          platformName: 'apple_music',
          title: attrs?['name'] ?? '',
          url: attrs?['url'],
          thumbnailUrl: attrs?['artwork']?['url']
              ?.replaceAll('{w}', '500')
              ?.replaceAll('{h}', '500'),
          platformId: artist['id'],
          contentType: 'song',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PlatformResult>> getArtistSongs(String artistId) async {
    if (_developerToken == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/catalog/us/artists/$artistId/albums?limit=10'),
        headers: _headers,
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final albums = data['data'] as List? ?? [];

      return albums.map((album) {
        final attrs = album['attributes'];
        return PlatformResult(
          platformName: 'apple_music',
          title: attrs?['name'] ?? '',
          url: attrs?['url'],
          thumbnailUrl: attrs?['artwork']?['url']
              ?.replaceAll('{w}', '500')
              ?.replaceAll('{h}', '500'),
          platformId: album['id'],
          contentType: 'song',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
