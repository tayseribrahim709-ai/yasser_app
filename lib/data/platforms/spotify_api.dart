import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/platform_result.dart';

class SpotifyApi {
  static const String _baseUrl = 'https://api.spotify.com/v1';
  String? _accessToken;

  void setAccessToken(String token) {
    _accessToken = token;
  }

  Future<List<PlatformResult>> getArtistTopTracks(String artistId) async {
    if (_accessToken == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/artists/$artistId/top-tracks?market=US'),
        headers: {'Authorization': 'Bearer $_accessToken'},
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final tracks = data['tracks'] as List? ?? [];

      return tracks.map((track) {
        final album = track['album'];
        final images = album['images'] as List? ?? [];
        return PlatformResult(
          platformName: 'spotify',
          title: track['name'] ?? '',
          url: track['external_urls']?['spotify'],
          thumbnailUrl: images.isNotEmpty ? images[0]['url'] as String? : null,
          platformId: track['id'],
          duration: '${(track['duration_ms'] as int?) ?? 0}',
          contentType: 'song',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PlatformResult>> searchArtist(String query) async {
    if (_accessToken == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search?q=$query&type=artist&limit=5'),
        headers: {'Authorization': 'Bearer $_accessToken'},
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final artists = data['artists']['items'] as List? ?? [];

      return artists.map((artist) {
        final images = artist['images'] as List? ?? [];
        return PlatformResult(
          platformName: 'spotify',
          title: artist['name'] ?? '',
          url: artist['external_urls']?['spotify'],
          thumbnailUrl: images.isNotEmpty ? images[0]['url'] as String? : null,
          platformId: artist['id'],
          contentType: 'song',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PlatformResult>> getArtistAlbums(String artistId) async {
    if (_accessToken == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/artists/$artistId/albums?limit=10&market=US'),
        headers: {'Authorization': 'Bearer $_accessToken'},
      );

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final items = data['items'] as List? ?? [];

      return items.map((album) {
        final images = album['images'] as List? ?? [];
        return PlatformResult(
          platformName: 'spotify',
          title: album['name'] ?? '',
          url: album['external_urls']?['spotify'],
          thumbnailUrl: images.isNotEmpty ? images[0]['url'] as String? : null,
          platformId: album['id'],
          contentType: 'song',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
